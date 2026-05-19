CC = gcc
FLEX = flex
BISON = bison

# 默认目标
parser: lex.l syntax.y
	$(BISON) -d syntax.y
	$(FLEX) lex.l
	$(CC) syntax.tab.c lex.yy.c -o parser

# 清理生成的中间文件和可执行文件
clean:
	rm -f parser lex.yy.c syntax.tab.c syntax.tab.h