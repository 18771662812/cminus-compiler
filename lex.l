%{
#include "syntax.tab.h" // 引入 Bison 生成的头文件，里面有 Token 的定义
%}

/* 告诉 flex 遇到文件结束时不要调用 yywrap */
%option noyywrap

%%

"int"       { return TYPE; }
[a-zA-Z_][a-zA-Z0-9_]* { return ID; }
";"         { return SEMI; }
[ \t\n\r]+  { /* 忽略空格、制表符和换行符 */ }
.           { printf("Error type A : Mysterious character \"%s\"\n", yytext); }

%%