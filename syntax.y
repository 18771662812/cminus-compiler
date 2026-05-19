%{
#include <stdio.h>
// 声明词法分析器中的函数，避免编译警告
extern int yylex();
void yyerror(const char *s);
%}

/* 定义来自 Flex 的 Token */
%token TYPE ID SEMI

%%
/* 极简语法规则：一个程序就是 "类型 变量名 分号" */
Program: TYPE ID SEMI { printf("恭喜！语法分析成功！这是一句合法的声明。\n"); }
       ;
%%

/* 语法错误处理函数 */
void yyerror(const char *s) {
    printf("Error type B : Syntax error\n");
}

int main(int argc, char **argv) {
    printf("请输入极简 CMINUS 代码 (例如 int a;)，输入完毕按 Ctrl+D 结束:\n");
    yyparse(); // 启动语法分析
    return 0;
}