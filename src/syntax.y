%{
#include <stdio.h>
#include <stdlib.h>
#include "ast.h"

extern int yylex();
extern int yylineno;
extern FILE *yyin;
int has_error = 0;
TreeNode *root = NULL;

void yyerror(const char *s);
%}

%locations
%define parse.error verbose

%union {
    struct TreeNode *node;
}

/* Token declarations */
%token <node> TYPE ID INT FLOAT
%token <node> STRUCT RETURN IF ELSE WHILE
%token <node> SEMI COMMA ASSIGNOP RELOP PLUS MINUS STAR DIV AND OR DOT NOT
%token <node> LP RP LB RB LC RC

/* Non-terminal type declarations */
%type <node> Program ExtDefList ExtDef ExtDecList
%type <node> Specifier StructSpecifier OptTag Tag
%type <node> VarDec FunDec VarList ParamDec
%type <node> CompSt StmtList Stmt DefList Def DecList Dec
%type <node> Exp Args

/* Precedence: lowest to highest (Bison order)
   Priority 8 (lowest) → Priority 1 (highest) */
%right ASSIGNOP
%left OR
%left AND
%left RELOP
%left PLUS MINUS
%left STAR DIV
%right NOT
%right UMINUS
%left DOT
%left LB

%expect 2

%%

/* ===== 1. High-level Definitions ===== */

Program: ExtDefList {
    $$ = createNode("Program", @$.first_line, 0);
    if ($1 != NULL) addChild($$, $1);
    root = $$;
}
;

ExtDefList: ExtDef ExtDefList {
    $$ = createNode("ExtDefList", @$.first_line, 0);
    addChild($$, $1);
    if ($2 != NULL) addChild($$, $2);
}
| /* epsilon */ {
    $$ = NULL;
}
;

ExtDef: Specifier ExtDecList SEMI {
    $$ = createNode("ExtDef", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
    addChild($$, $3);
}
| Specifier SEMI {
    $$ = createNode("ExtDef", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
}
| Specifier FunDec CompSt {
    $$ = createNode("ExtDef", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
    addChild($$, $3);
}
;

ExtDecList: VarDec {
    $$ = createNode("ExtDecList", @$.first_line, 0);
    addChild($$, $1);
}
| VarDec COMMA ExtDecList {
    $$ = createNode("ExtDecList", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
    addChild($$, $3);
}
;

/* ===== 2. Specifiers ===== */

Specifier: TYPE {
    $$ = createNode("Specifier", @$.first_line, 0);
    addChild($$, $1);
}
| StructSpecifier {
    $$ = createNode("Specifier", @$.first_line, 0);
    addChild($$, $1);
}
;

StructSpecifier: STRUCT OptTag LC DefList RC {
    $$ = createNode("StructSpecifier", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
    addChild($$, $3);
    addChild($$, $4);
    addChild($$, $5);
}
| STRUCT Tag {
    $$ = createNode("StructSpecifier", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
}
;

OptTag: ID {
    $$ = createNode("OptTag", @$.first_line, 0);
    addChild($$, $1);
}
| /* epsilon */ {
    $$ = NULL;
}
;

Tag: ID {
    $$ = createNode("Tag", @$.first_line, 0);
    addChild($$, $1);
}
| /* epsilon */ {
    $$ = NULL;
}
;

/* ===== 3. Declarators ===== */

VarDec: ID {
    $$ = createNode("VarDec", @$.first_line, 0);
    addChild($$, $1);
}
| VarDec LB INT RB {
    $$ = createNode("VarDec", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
    addChild($$, $3);
    addChild($$, $4);
}
;

FunDec: ID LP VarList RP {
    $$ = createNode("FunDec", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
    addChild($$, $3);
    addChild($$, $4);
}
| ID LP RP {
    $$ = createNode("FunDec", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
    addChild($$, $3);
}
;

VarList: ParamDec COMMA VarList {
    $$ = createNode("VarList", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
    addChild($$, $3);
}
| ParamDec {
    $$ = createNode("VarList", @$.first_line, 0);
    addChild($$, $1);
}
;

ParamDec: Specifier VarDec {
    $$ = createNode("ParamDec", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
}
;

/* ===== 4. Statements ===== */

CompSt: LC DefList StmtList RC {
    $$ = createNode("CompSt", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
    addChild($$, $3);
    addChild($$, $4);
}
;

StmtList: Stmt StmtList {
    $$ = createNode("StmtList", @$.first_line, 0);
    addChild($$, $1);
    if ($2 != NULL) addChild($$, $2);
}
| /* epsilon */ {
    $$ = NULL;
}
;

Stmt: Exp SEMI {
    $$ = createNode("Stmt", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
}
| CompSt {
    $$ = createNode("Stmt", @$.first_line, 0);
    addChild($$, $1);
}
| RETURN Exp SEMI {
    $$ = createNode("Stmt", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
    addChild($$, $3);
}
| IF LP Exp RP Stmt {
    $$ = createNode("Stmt", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
    addChild($$, $3);
    addChild($$, $4);
    addChild($$, $5);
}
| IF LP Exp RP Stmt ELSE Stmt {
    $$ = createNode("Stmt", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
    addChild($$, $3);
    addChild($$, $4);
    addChild($$, $5);
    addChild($$, $6);
    addChild($$, $7);
}
| WHILE LP Exp RP Stmt {
    $$ = createNode("Stmt", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
    addChild($$, $3);
    addChild($$, $4);
    addChild($$, $5);
}
| error SEMI {
    $$ = NULL;
}
;

/* ===== 5. Local Definitions ===== */

DefList: Def DefList {
    $$ = createNode("DefList", @$.first_line, 0);
    addChild($$, $1);
    if ($2 != NULL) addChild($$, $2);
}
| /* epsilon */ {
    $$ = NULL;
}
;

Def: Specifier DecList SEMI {
    $$ = createNode("Def", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
    addChild($$, $3);
}
;

DecList: Dec {
    $$ = createNode("DecList", @$.first_line, 0);
    addChild($$, $1);
}
| Dec COMMA DecList {
    $$ = createNode("DecList", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
    addChild($$, $3);
}
;

Dec: VarDec {
    $$ = createNode("Dec", @$.first_line, 0);
    addChild($$, $1);
}
| VarDec ASSIGNOP Exp {
    $$ = createNode("Dec", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
    addChild($$, $3);
}
;

/* ===== 6. Expressions ===== */

Exp: Exp ASSIGNOP Exp {
    $$ = createNode("Exp", @$.first_line, 0);
    addChild($$, $1); addChild($$, $2); addChild($$, $3);
}
| Exp AND Exp {
    $$ = createNode("Exp", @$.first_line, 0);
    addChild($$, $1); addChild($$, $2); addChild($$, $3);
}
| Exp OR Exp {
    $$ = createNode("Exp", @$.first_line, 0);
    addChild($$, $1); addChild($$, $2); addChild($$, $3);
}
| Exp RELOP Exp {
    $$ = createNode("Exp", @$.first_line, 0);
    addChild($$, $1); addChild($$, $2); addChild($$, $3);
}
| Exp PLUS Exp {
    $$ = createNode("Exp", @$.first_line, 0);
    addChild($$, $1); addChild($$, $2); addChild($$, $3);
}
| Exp MINUS Exp {
    $$ = createNode("Exp", @$.first_line, 0);
    addChild($$, $1); addChild($$, $2); addChild($$, $3);
}
| Exp STAR Exp {
    $$ = createNode("Exp", @$.first_line, 0);
    addChild($$, $1); addChild($$, $2); addChild($$, $3);
}
| Exp DIV Exp {
    $$ = createNode("Exp", @$.first_line, 0);
    addChild($$, $1); addChild($$, $2); addChild($$, $3);
}
| MINUS Exp %prec UMINUS {
    $$ = createNode("Exp", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
}
| NOT Exp {
    $$ = createNode("Exp", @$.first_line, 0);
    addChild($$, $1);
    addChild($$, $2);
}
| LP Exp RP {
    $$ = createNode("Exp", @$.first_line, 0);
    addChild($$, $1); addChild($$, $2); addChild($$, $3);
}
| ID LP Args RP {
    $$ = createNode("Exp", @$.first_line, 0);
    addChild($$, $1); addChild($$, $2); addChild($$, $3); addChild($$, $4);
}
| ID LP RP {
    $$ = createNode("Exp", @$.first_line, 0);
    addChild($$, $1); addChild($$, $2); addChild($$, $3);
}
| Exp LB Exp RB {
    $$ = createNode("Exp", @$.first_line, 0);
    addChild($$, $1); addChild($$, $2); addChild($$, $3); addChild($$, $4);
}
| Exp DOT ID {
    $$ = createNode("Exp", @$.first_line, 0);
    addChild($$, $1); addChild($$, $2); addChild($$, $3);
}
| ID {
    $$ = createNode("Exp", @$.first_line, 0);
    addChild($$, $1);
}
| INT {
    $$ = createNode("Exp", @$.first_line, 0);
    addChild($$, $1);
}
| FLOAT {
    $$ = createNode("Exp", @$.first_line, 0);
    addChild($$, $1);
}
;

/* ===== 7. Arguments ===== */

Args: Exp COMMA Args {
    $$ = createNode("Args", @$.first_line, 0);
    addChild($$, $1); addChild($$, $2); addChild($$, $3);
}
| Exp {
    $$ = createNode("Args", @$.first_line, 0);
    addChild($$, $1);
}
;

%%

void yyerror(const char *s) {
    printf("Error type B at Line %d: %s.\n", yylineno, s);
    has_error = 1;
}

int main(int argc, char **argv) {
    if (argc < 2) {
        fprintf(stderr, "Usage: %s <input_file>\n", argv[0]);
        return 1;
    }

    yyin = fopen(argv[1], "r");
    if (yyin == NULL) {
        fprintf(stderr, "Cannot open file: %s\n", argv[1]);
        return 1;
    }

    yyparse();
    fclose(yyin);

    if (!has_error && root != NULL) {
        printTree(root, 0);
        freeTree(root);
    }

    return has_error ? 1 : 0;
}
