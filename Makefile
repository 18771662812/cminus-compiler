CC = gcc
FLEX = flex
BISON = bison
CFLAGS = -Wall
SRC = src

parser: $(SRC)/lex.l $(SRC)/syntax.y $(SRC)/ast.c $(SRC)/ast.h
	$(BISON) -d $(SRC)/syntax.y -o $(SRC)/syntax.tab.c
	$(FLEX) -o $(SRC)/lex.yy.c $(SRC)/lex.l
	$(CC) $(CFLAGS) $(SRC)/syntax.tab.c $(SRC)/lex.yy.c $(SRC)/ast.c -o parser

clean:
	rm -f parser $(SRC)/lex.yy.c $(SRC)/syntax.tab.c $(SRC)/syntax.tab.h
