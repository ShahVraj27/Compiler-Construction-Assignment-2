/*
 * yacc.y  –  Parser template for Assignment 2
 *
 * TODO: Complete this file so that the interpreter:
 *   1. Evaluates integer arithmetic expressions (+, -, *, /, postfix !).
 *   2. Evaluates string concatenation (str + str).
 *   3. Detects and reports type errors for mixed-type operations.
 *   4. Stores and retrieves typed variables via a symbol table.
 *   5. Prints values with  print expr ;
 *
 * The Value type and ValType enum are already provided via %code requires.
 * You must:
 *   a) Add all helper functions (print_value, free_value, type_error,
 *      fact, symbol table get/set) inside a %code { } block so they
 *      see the complete Value type.
 *   b) Embed  Value val  directly in %union.
 *   c) Declare %type <val> expr and write semantic actions for each rule.
 */

/* ================================================================
 * %code requires – emitted into y.tab.h so lex.l also sees Value.
 * DO NOT MODIFY THIS BLOCK.
 * ================================================================ */
%code requires {
    typedef enum { T_INT, T_STR } ValType;

    typedef struct {
        ValType type;
        union {
            int   ival;
            char *sval;   /* heap-allocated; owner is responsible for free() */
        } u;
    } Value;
}

/* ================================================================
 * %{ %}  – #includes only (Value is not yet defined here).
 * ================================================================ */
%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int  yylex(void);
extern int  yylineno;
extern FILE *yyin;

void yyerror(const char *s) {
    fprintf(stderr, "Parse error at line %d: %s\n", yylineno, s);
    exit(1);
}
%}

/* ================================================================
 * %union – TODO: add Value val field here
 * ================================================================ */
%union {
    int   num;   /* NUMBER token  */
    char *str;   /* STR token     */
    char *id;    /* IDENT token   */
    /* TODO: ...... */
}

%token <num>  NUMBER
%token <str>  STR
%token <id>   IDENT
%token         PRINT

/* TODO: define type of `expr` */
/* TODO: Now define appropriate associativigy and precedence of vatious operators*/

%code {
/* TODO ================================================================
 *   Implement the following functions and use them in your semantic actions:
 * ================================================================ */
/* ================================================================
 *  Define Symbol table here  –  maps names to Value. You can use any data structure you like (array, linked list, hash table, etc.) but it must be implemented from scratch (no external libraries).
 * ================================================================ */
    static void  print_value(Value v) {
        // TODO printf("%d\n") or printf("%s\n") depending on type 
    }
    static void  free_value(Value *v) {
        // TODO free string if type is of type string. Set the appropriate pointer to NULL after free.
    }
    static void  type_error(const char *op) {
        fprintf(stdout, "Type error: operator '%s' not supported for these operand types\n", op);
        exit(1);
    }
    static int   fact(int n) {
        // TODO compute factorial, check for negative input. Use the following error message for negative input: 
        // "Error: factorial of negative number\n" and exit with code 1.
    }
    static Value get_var(const char *name) {
        // TODO lookup variable in symbol table, return a defensive copy of the value (strdup string if type is string).
        // If variable not found, fprintf(stdout, "Error: variable '%s' not defined\n", name); and exit with code 1.
    }
    static void  set_var(char *name, Value val) {
        // TODO set variable in symbol table, taking ownership of both name and val (including char* inside val).
        // If variable already exists, free the old value (use free_value) before replacing it.
    }
}
%%

program:
    stmt_list
    ;

stmt_list:
      /* empty */
    | stmt_list stmt
    ;

stmt:
      IDENT '=' expr ';'   { /* TODO: here you should set the variable in symbol table. */ }
    | PRINT expr ';'       { /* TODO: call print_value, then free_value */ }
    ;

expr:
    /* TODO: implement semantic actions for all expressions below. For each operator, 
    check operand types and either compute the result or call type_error. */
    | expr '+' expr    { /* TODO: Take semantic action */ }
    | // TODO - do it for other arithmetic operators
    | expr '!'          
    | '(' expr ')'       
    | NUMBER             { /* TODO: create a Value of type T_INT with the number */ }
    | STR                { /* TODO: create a Value of type T_STR with the string (already strdup'd by lexer) */ }
    | IDENT              { /* TODO: lookup variable in symbol table, then free $1 */ }
    ;
%%
