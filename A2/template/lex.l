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
 *.  4. Do the similar stuff for a multi line comment that begins with slash-star and ends with star-slash.
 *        - Handle escape sequences: \n, \t, \", \\.
 *        - Handle a literal newline (multi-line string and comment support).
 *        - Copy any other character into buf.
 */

#include "y.tab.h"
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

void yyerror(const char *s);

#define MAX_STR 4096
static char  buf[MAX_STR];
static char *bp;

static char *dup_string(const char *s) {
    char *copy = (char *)malloc(strlen(s) + 1);
    if (!copy) {
        perror("malloc");
        exit(1);
    }
    return strcpy(copy, s);
}

static void append_text(const char *text, size_t len) {
    if (bp + len >= buf + MAX_STR) {
        fprintf(stderr, "Error: string literal too long\n");
        exit(1);
    }
    memcpy(bp, text, len);
    bp += len;
}

%}

%option noyywrap
%option yylineno

%x STRING COMMENT

digit   [0-9]
id      [a-zA-Z_][a-zA-Z0-9_]*

%%

"print"          { return PRINT; }

{digit}+         { yylval.num = atoi(yytext); return NUMBER; }

{id}             { yylval.id = dup_string(yytext); return IDENT; }

[=;+*\/!()\-]    { return yytext[0]; }

"\""             { bp = buf; BEGIN(STRING); }

<STRING>"\""     {
                    *bp = '\0';
                    yylval.str = dup_string(buf);
                    BEGIN(INITIAL);
                    return STR;
                 }
<STRING>\\n      { append_text("\n", 1); }
<STRING>\\t      { append_text("\t", 1); }
<STRING>\\\"     { append_text("\"", 1); }
<STRING>\\\\     { append_text("\\", 1); }
<STRING>\\\n     { append_text("\n", 1); }
<STRING>\\[^nt\"\\\n] { append_text(yytext + 1, 1); }
<STRING>\n       { append_text("\n", 1); }
<STRING>[^\\\"\n]+ { append_text(yytext, (size_t)yyleng); }
<STRING>.        { append_text(yytext, 1); }
<STRING><<EOF>>  {
                    yyerror("unterminated string literal");
                 }

"/*"             { BEGIN(COMMENT); }

<COMMENT>"*/"    { BEGIN(INITIAL); }
<COMMENT>(.|\n)  { /* skip comment content */ }
<COMMENT><<EOF>> {
                    yyerror("unterminated comment");
                 }

[ \t\r\n]+       { /* skip whitespace */ }

.                { return yytext[0]; }

%%
