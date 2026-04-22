/*
 * driver.c  –  Entry point for the mini expression interpreter
 *
 * Usage:
 *   ./minic          reads from stdin
 *   ./minic file.src reads from file
 *
 * This file calls yyparse(), which drives the whole lexer + parser loop.
 * All evaluation is performed inside the semantic actions in yacc.y.
 */

#include <stdio.h>
#include <stdlib.h>

/* Provided by bison-generated y.tab.c */
extern int   yyparse(void);
extern FILE *yyin;

int main(int argc, char **argv) {
    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (!yyin) {
            perror(argv[1]);
            return 1;
        }
    } else {
        yyin = stdin;
    }

    int rc = yyparse();   /* parse and evaluate the whole program */

    if (yyin != stdin) fclose(yyin);
    return rc;
}
