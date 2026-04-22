# Makefile for the mini expression interpreter
#
# Build chain:
#   yacc.y  --(bison)-->  y.tab.c  y.tab.h
#   lex.l   --(flex) -->  lex.yy.c          (depends on y.tab.h for token codes)
#   lex.yy.c  y.tab.c  driver.c  --(gcc)--> minic

CC     = gcc
FLEX   = flex
BISON  = bison
CFLAGS = -Wall -Wno-unused-function -g

# On some Linux systems the flex library is -lfl; on others it is -ll.
# Try -lfl first; fall back to empty if needed.
LIBS   = -ll

.PHONY: all clean test

all: minic

# ---- bison: generate parser + header --------------------------------
y.tab.c y.tab.h: yacc.y
	$(BISON) -d -o y.tab.c yacc.y

# ---- flex: generate lexer (needs y.tab.h for token #defines) --------
lex.yy.c: lex.l y.tab.h
	$(FLEX) -o lex.yy.c lex.l

# ---- link everything -------------------------------------------------
minic: lex.yy.c y.tab.c driver.c
	$(CC) $(CFLAGS) -o minic lex.yy.c y.tab.c driver.c $(LIBS)

# ---- quick smoke test -----------------------------------------------
test: minic
	@echo "=== integer arithmetic ==="
	@echo 'x = 3 + 4 * 2 ; print x ;' | ./minic
	@echo "=== factorial ==="
	@echo 'print 5! ;' | ./minic
	@echo "=== string concatenation ==="
	@printf 'a = "Hello, " ; b = "World!" ; print a + b ;' | ./minic
	@echo "=== multi-line string ==="
	@printf 'print "line1\nline2\nline3" ;' | ./minic
	@echo "=== syntax error - 1 ==="
	@printf 'print 45+3* ;' | ./minic
	

clean:
	rm -f lex.yy.c y.tab.c y.tab.h minic
