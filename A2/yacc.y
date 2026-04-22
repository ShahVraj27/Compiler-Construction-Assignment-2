/*
 * yacc.y  –  Parser template for Assignment 2
 *
 * TODO: Complete this file so that the interpreter:
 * 1. Evaluates integer arithmetic expressions (+, -, *, /, postfix !).
 * 2. Evaluates string concatenation (str + str).
 * 3. Detects and reports type errors for mixed-type operations.
 * 4. Stores and retrieves typed variables via a symbol table.
 * 5. Prints values with  print expr ;
 *
 * The Value type and ValType enum are already provided via %code requires.
 * You must:
 * a) Add all helper functions (print_value, free_value, type_error,
 * fact, symbol table get/set) inside a %code { } block so they
 * see the complete Value type.
 * b) Embed  Value val  directly in %union.
 * c) Declare %type <val> expr and write semantic actions for each rule.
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
    int   num;      /* NUMBER token  */
    char *str;      /* STR token     */
    char *id;       /* IDENT token   */
    /* TODO: ...... */
    Value val;
}

%token <num>  NUMBER
%token <str>  STR
%token <id>   IDENT
%token         PRINT

/* TODO: define type of `expr` */
%type <val> expr

/* TODO: Now define appropriate associativigy and precedence of vatious operators*/
%left  '+' '-'
%left  '*' '/'
%right UMINUS
%right '!'

%code {
/* TODO ================================================================
 * Implement the following functions and use them in your semantic actions:
 * ================================================================ */

/* ================================================================
 * Define Symbol table here  –  maps names to Value.
 * You can use any data structure you like (array, linked list, hash table, etc.) but it must be implemented from scratch (no external libraries).
 * ================================================================ */
#define SYM_MAX 256
static struct { char *name; Value val; } sym_table[SYM_MAX];
static int sym_count = 0;

    static void  print_value(Value v) {
        // TODO printf("%d\n") or printf("%s\n") depending on type
        if (v.type == T_INT) printf("%d\n", v.u.ival);
        else                 printf("%s\n", v.u.sval);
    }

    static void  free_value(Value *v) {
        // TODO free string if type is of type string. Set the appropriate pointer to NULL after free.
        if (v->type == T_STR) { 
            free(v->u.sval);
            v->u.sval = NULL; 
        }
    }

    static void  type_error(const char *op) {
        fprintf(stdout, "Type error: operator '%s' not supported for these operand types\n", op);
        exit(1);
    }

    static int   fact(int n) {
        // TODO compute factorial, check for negative input. 
        // Use the following error message for negative input: 
        // "Error: factorial of negative number\n" and exit with code 1.
        if (n < 0) { 
            fprintf(stdout, "Error: factorial of negative number\n");
            exit(1); 
        }
        return n == 0 ? 1 : n * fact(n - 1);
    }

    static Value get_var(const char *name) {
        // TODO lookup variable in symbol table, return a defensive copy of the value (strdup string if type is string).
        // If variable not found, fprintf(stdout, "Error: variable '%s' not defined\n", name); and exit with code 1.
        for (int i = 0; i < sym_count; i++) {
            if (strcmp(sym_table[i].name, name) == 0) {
                Value v = sym_table[i].val;
                if (v.type == T_STR) v.u.sval = strdup(v.u.sval);
                return v;
            }
        }
        fprintf(stdout, "Error: variable '%s' not defined\n", name);
        exit(1);
    }

    static void  set_var(char *name, Value val) {
        // TODO set variable in symbol table, taking ownership of both name and val (including char* inside val).
        // If variable already exists, free the old value (use free_value) before replacing it.
        for (int i = 0; i < sym_count; i++) {
            if (strcmp(sym_table[i].name, name) == 0) {
                free(sym_table[i].name);
                free_value(&sym_table[i].val);
                sym_table[i].name = name;
                sym_table[i].val  = val;
                return;
            }
        }
        sym_table[sym_count].name = name;
        sym_table[sym_count].val  = val;
        sym_count++;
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
      IDENT '=' expr ';'   { /* TODO: here you should set the variable in symbol table. */ set_var($1, $3); }
    | PRINT expr ';'       { /* TODO: call print_value, then free_value */ print_value($2); free_value(&$2); }
    ;

expr:
    /* TODO: implement semantic actions for all expressions below.
       For each operator, check operand types and either compute the result or call type_error. */
      expr '+' expr    { 
          /* TODO: Take semantic action */ 
          if ($1.type == T_INT && $3.type == T_INT) {
              $$.type = T_INT;
              $$.u.ival = $1.u.ival + $3.u.ival;
          } else if ($1.type == T_STR && $3.type == T_STR) {
              $$.type = T_STR;
              $$.u.sval = malloc(strlen($1.u.sval) + strlen($3.u.sval) + 1);
              strcpy($$.u.sval, $1.u.sval); strcat($$.u.sval, $3.u.sval);
              free_value(&$1); free_value(&$3);
          } else { 
              type_error("+");
          }
      }
    | // TODO - do it for other arithmetic operators
      expr '-' expr    {
          if ($1.type != T_INT || $3.type != T_INT) type_error("-");
          $$.type = T_INT; $$.u.ival = $1.u.ival - $3.u.ival;
      }
    | expr '*' expr    {
          if ($1.type != T_INT || $3.type != T_INT) type_error("*");
          $$.type = T_INT; $$.u.ival = $1.u.ival * $3.u.ival;
      }
    | expr '/' expr    {
          if ($1.type != T_INT || $3.type != T_INT) type_error("/");
          if ($3.u.ival == 0) { fprintf(stdout, "Error: division by zero\n"); exit(1); }
          $$.type = T_INT; $$.u.ival = $1.u.ival / $3.u.ival;
      }
    | expr '!'         {
          if ($1.type != T_INT) type_error("!");
          $$.type = T_INT; $$.u.ival = fact($1.u.ival);
      }
    | '-' expr %prec UMINUS {
          if ($2.type != T_INT) type_error("-");
          $$.type = T_INT; $$.u.ival = -$2.u.ival;
      }
    | '(' expr ')'     { $$ = $2; }
    | NUMBER           { /* TODO: create a Value of type T_INT with the number */ $$.type = T_INT; $$.u.ival = $1; }
    | STR              { /* TODO: create a Value of type T_STR with the string (already strdup'd by lexer) */ $$.type = T_STR; $$.u.sval = $1; }
    | IDENT            { /* TODO: lookup variable in symbol table, then free $1 */ $$ = get_var($1); free($1); }
    ;

%%