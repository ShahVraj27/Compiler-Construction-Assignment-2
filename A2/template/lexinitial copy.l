%{
/*
 * lex.l  –  Lexer template for Assignment 2
 *
 * TODO: Implement the following:
 *   1. Declare %x exclusive start conditions for STRING and COMMENT.
 *   2. Declare a buffer (e.g. char buf[4096]) and a pointer (char *bp)
 *      in the prologue for accumulating string/comment characters.
 *   3. Inside the string state, consider everything, even comments as a part of the string till you get a closing quote.
 *.     Then return STR; 
 *.  4. Do the similar stuff for a multi line comment that begins with /* and ends with slash star.
 *        - Handle escape sequences: \n, \t, \", \\.
 *        - Handle a literal newline (multi-line string and comment support).
 *        - Copy any other character into buf.
 */

#include "y.tab.h"
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

void yyerror(const char *s);

/* TODO: Declare buf, bp, line_count here */

%}

%option noyywrap
%option yylineno

/* TODO: Declare %x start conditions here for strings and comments*/

digit   [0-9]
id      [a-zA-Z_][a-zA-Z0-9_]*

%%

"print"          { return PRINT; }

{digit}+         { yylval.num = atoi(yytext); return NUMBER; }

{id}             { yylval.id = strdup(yytext); return IDENT; }

"="              { return '='; }
";"              { return ';'; }
"+"              { return '+'; }
// TODO: Add rules for other operators such as -, *, /, ! and parentheses

/* TODO: Add multiline string literal rules finally return STR */

/* TODO: Add multiline block comment rules (enter COMMENT state, discard content) */

[ \t\r\n]+       { /* skip whitespace */ }

.                { return yytext[0]; }

%%
