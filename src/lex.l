%{
#include "syntax.tab.h"
#include "ast.h"
#include <string.h>
#include <stdlib.h>

extern int has_error;
int comment_depth = 0;

#define YY_USER_ACTION yylloc.first_line = yylineno; yylloc.last_line = yylineno;
%}

%option noyywrap
%option yylineno
%option noinput nounput

%x COMMENT

%%

    /* --- 1. Whitespace --- */
[ \t\r]+   { /* skip */ }
\n         { /* yylineno is auto-incremented by flex */ }

    /* --- 2. Comments (Optional 1.3) --- */
"//".*     { /* single-line comment: consume to end of line */ }

"/*" {
    comment_depth = 1;
    BEGIN(COMMENT);
}

<COMMENT>"/*" {
    comment_depth++;
    printf("Error type A at Line %d: Nested multi-line comments are not allowed.\n", yylineno);
    has_error = 1;
}

<COMMENT>"*/" {
    comment_depth--;
    if (comment_depth <= 0) {
        comment_depth = 0;
        BEGIN(INITIAL);
    }
}

<COMMENT>\n   { /* newline inside comment: yylineno increments automatically */ }

<COMMENT>.    { /* consume any character inside comment */ }

<COMMENT><<EOF>> {
    printf("Error type A at Line %d: Unclosed multi-line comment.\n", yylineno);
    has_error = 1;
    BEGIN(INITIAL);
    return 0;
}

    /* --- 3. Keywords (must precede ID rule) --- */
"int"     { yylval.node = createTerminalNode("TYPE", yylineno, "int"); return TYPE; }
"float"   { yylval.node = createTerminalNode("TYPE", yylineno, "float"); return TYPE; }
"struct"  { yylval.node = createTerminalNode("STRUCT", yylineno, NULL); return STRUCT; }
"return"  { yylval.node = createTerminalNode("RETURN", yylineno, NULL); return RETURN; }
"if"      { yylval.node = createTerminalNode("IF", yylineno, NULL); return IF; }
"else"    { yylval.node = createTerminalNode("ELSE", yylineno, NULL); return ELSE; }
"while"   { yylval.node = createTerminalNode("WHILE", yylineno, NULL); return WHILE; }

    /* --- 4. Integer literals (Optional 1.1: hex + octal) --- */

    /* 4a. Valid hexadecimal: 0x / 0X followed by hex digits */
0[xX][0-9a-fA-F]+ {
    long val = strtol(yytext, NULL, 16);
    char buf[32];
    snprintf(buf, sizeof(buf), "%ld", val);
    yylval.node = createTerminalNode("INT", yylineno, buf);
    return INT;
}

    /* 4b. Malformed hexadecimal: starts with 0x/0X but has invalid chars beyond valid prefix */
0[xX][0-9a-zA-Z_]* {
    printf("Error type A at Line %d: Malformed hexadecimal integer \"%s\".\n", yylineno, yytext);
    has_error = 1;
    yylval.node = createTerminalNode("INT", yylineno, "0");
    return INT;
}

    /* 4c. Valid octal: starts with 0, followed by octal digits 0-7 only */
0[0-7]+ {
    long val = strtol(yytext, NULL, 8);
    char buf[32];
    snprintf(buf, sizeof(buf), "%ld", val);
    yylval.node = createTerminalNode("INT", yylineno, buf);
    return INT;
}

    /* 4d. Malformed octal: starts with 0 but contains 8 or 9 */
0[0-9]*[89]+[0-9]* {
    printf("Error type A at Line %d: Malformed octal integer \"%s\".\n", yylineno, yytext);
    has_error = 1;
    yylval.node = createTerminalNode("INT", yylineno, "0");
    return INT;
}

    /* 4e. Decimal: single 0 or non-zero-starting decimal */
0|[1-9][0-9]* {
    yylval.node = createTerminalNode("INT", yylineno, yytext);
    return INT;
}

    /* --- 5. Floating-point literals (Optional 1.2: exponential) --- */

    /* 5a. Valid exponential float: digits.digits E/e [+-] digits */
([0-9]*\.[0-9]+|[0-9]+\.[0-9]*)[eE][+-]?[0-9]+ {
    double val = atof(yytext);
    char buf[64];
    snprintf(buf, sizeof(buf), "%g", val);
    yylval.node = createTerminalNode("FLOAT", yylineno, buf);
    return FLOAT;
}

    /* 5b. Incomplete exponential float: has E/e but missing exponent digits */
([0-9]*\.[0-9]+|[0-9]+\.[0-9]*)[eE][+-]? {
    printf("Error type A at Line %d: Malformed exponential float \"%s\".\n", yylineno, yytext);
    has_error = 1;
    yylval.node = createTerminalNode("FLOAT", yylineno, "0.0");
    return FLOAT;
}

    /* 5c. Normal float (required) */
[0-9]+\.[0-9]+ {
    yylval.node = createTerminalNode("FLOAT", yylineno, yytext);
    return FLOAT;
}

    /* --- 6. Multi-character operators --- */
">="  { yylval.node = createTerminalNode("RELOP", yylineno, ">="); return RELOP; }
"<="  { yylval.node = createTerminalNode("RELOP", yylineno, "<="); return RELOP; }
"=="  { yylval.node = createTerminalNode("RELOP", yylineno, "=="); return RELOP; }
"!="  { yylval.node = createTerminalNode("RELOP", yylineno, "!="); return RELOP; }
"&&"  { yylval.node = createTerminalNode("AND", yylineno, NULL); return AND; }
"||"  { yylval.node = createTerminalNode("OR", yylineno, NULL); return OR; }

    /* --- 7. Single-character operators and delimiters --- */
">"   { yylval.node = createTerminalNode("RELOP", yylineno, ">"); return RELOP; }
"<"   { yylval.node = createTerminalNode("RELOP", yylineno, "<"); return RELOP; }
"="   { yylval.node = createTerminalNode("ASSIGNOP", yylineno, NULL); return ASSIGNOP; }
"+"   { yylval.node = createTerminalNode("PLUS", yylineno, NULL); return PLUS; }
"-"   { yylval.node = createTerminalNode("MINUS", yylineno, NULL); return MINUS; }
"*"   { yylval.node = createTerminalNode("STAR", yylineno, NULL); return STAR; }
"/"   { yylval.node = createTerminalNode("DIV", yylineno, NULL); return DIV; }
"!"   { yylval.node = createTerminalNode("NOT", yylineno, NULL); return NOT; }
"."   { yylval.node = createTerminalNode("DOT", yylineno, NULL); return DOT; }
";"   { yylval.node = createTerminalNode("SEMI", yylineno, NULL); return SEMI; }
","   { yylval.node = createTerminalNode("COMMA", yylineno, NULL); return COMMA; }
"("   { yylval.node = createTerminalNode("LP", yylineno, NULL); return LP; }
")"   { yylval.node = createTerminalNode("RP", yylineno, NULL); return RP; }
"["   { yylval.node = createTerminalNode("LB", yylineno, NULL); return LB; }
"]"   { yylval.node = createTerminalNode("RB", yylineno, NULL); return RB; }
"{"   { yylval.node = createTerminalNode("LC", yylineno, NULL); return LC; }
"}"   { yylval.node = createTerminalNode("RC", yylineno, NULL); return RC; }

    /* --- 8. Identifier --- */
[a-zA-Z_][a-zA-Z0-9_]* {
    yylval.node = createTerminalNode("ID", yylineno, yytext);
    return ID;
}

    /* --- 9. Catch-all for lexical errors --- */
. {
    printf("Error type A at Line %d: Mysterious character \"%s\".\n", yylineno, yytext);
    has_error = 1;
}

%%
