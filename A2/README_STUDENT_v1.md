# Assignment 2: Basic Expression Parsing

**Course:** CS F363 – Compiler Construction  
**Instructor:** Santonu Sarkar, CSIS BITS Pilani, K K Birla Goa Campus  
**Topic:** Lexical Analysis + Syntax-Directed Translation with Type Checking

---

## Objective

Extend a flex/bison-based mini-interpreter to support both **integer** and **string** values. You will:

1. Modify `lex.l` to tokenize multi-line string literals (with escape sequences) and block comments.
2. Modify `yacc.y` to perform type-aware expression evaluation — arithmetic for integers, concatenation for strings, and meaningful runtime errors for illegal operations.

---

## Files You Receive two days before the actual evaluation

| File | Purpose |
|---|---|
| `provided/driver.c` | Entry point — calls `yyparse()`. **Do not modify.** |
| `provided/Makefile` | Builds the `minic` binary. **Do not modify.** |
| `template/lex.l` | Lexer starter file with TODOs. **You implement.** |
| `template/yacc.y` | Parser starter file with TODOs. **You implement.** |

---

## Language Reference

Programs are sequences of statements:

```
x = 42 ;                    /* integer assignment                */
y = "hello" ;               /* string assignment                 */
print x + 1 ;               /* print integer expression          */
print y + " world" ;        /* print string (+ = concatenation)  */
z = 2 + 3! * 4 ;            /* postfix factorial binds tightest  */
/* block comment – ignored */
```

**Type rules (runtime enforcement):**

| Expression | Rule |
|----------------------------|----------------------------|
| `int + str` or `str + int` | **Runtime type error**             |
| `-`, `*`, `/`, `!`         | Integers only — type error if      |
|                            | applied to strings. Also check for | 
|                            | division by 0                      |
| undefined variable, e.g.   | **Runtime undefined-variable       |
| w=5; x=w+r;                |  error. r is undefined**           |
---

## What to Implement
### In `lex.l`
**1. Implement multiline STRING and COMMENT (as you have practiced in the class)**
***1.1. A multiline string will open with '"' and close with '"'***
Once a multiline (can be single line also) string is complete, return the token STR.
***1.2 Multiline Comment***
On '/*', enter COMMENT state. Discard all content, and return to INITIAL on '*/'. Never emit a token.

**2. Declare a buffer in the `%{ %}` :**
```
#define MAX_STR 4096
static char  buf[MAX_STR];
static char *bp;
```

---

### In `yacc.y`

**1. `%code requires { }`** — provided; contains the `Value` typedef. Do not change it.
**2. Add `Value val;` to `%union`** so that `expr` non-terminals carry a typed value.
**3. `%code { }` block** — implement all helpers here (after `%union` so `Value` is in scope):

| Function | Behaviour |
|---|---|
| `print_value(Value v)`           | Print int or string, followed by `\n`            |
| `free_value(Value *v)`           | Free heap string if `type == T_STR`              |
| `type_error(const char *op)`     | Print error to stderr, call `exit(1)`            |
| `fact(int n)`                    | Recursive factorial; returns -1 on error.        |
| `get_var(const char *name)`      | Symbol-table lookup; return a **defensive copy** |
| `set_var(char *name, Value val)` | Insert or update variable |

**4. `%type <val> expr`** — declare the non-terminal type.

**5. Add Semantic actions** for each `expr` rule. You have to use only one non terminal.

---

## Building and smoke testing

```bash
cp template/lex.l template/yacc.y provided/driver.c provided/Makefile .
make
echo 'print 2 + 3! ; /* postfix factorial binds tightest  */' | ./minic          # → 8
echo 'print "foo" + "bar" ;' | ./minic    # → foobar
```

---

## Test Case Overview

The autograder runs 10 graded tests worth 10 points each.

**Tests 01–05 check correct output (stdout compared):**

| Test  |                          What it tests                           |
|-------|------------------------------------------------------------------|
| 01-05 | Factorial mixed with arithmetic, operator precendence.           |
|       | Multi-line strings, concatenation. Variable reassignment with    |
|       | for both integers and strings. Multi-line block comments ignored |
|       | and valid code outside comment runs                              |

**Tests 06–10 check runtime errors:**

| Test  |           Error triggered                           |
|-------|-----------------------------------------------------|
| 06-10 | type mismatch, division by zero, undefined variable,|  
|       | operators applied to wrong types, and syntax error  |

**Two extra practice tests** (`extra01`, `extra02`) are provided separately so you can test your implementation end-to-end before submission.

---

## Important Notes

- `get_var` must return a **copy** of the stored value. If it returns a pointer into the symbol table and you then free it, subsequent lookups will use a dangling pointer.
- The `%code requires { }` block is emitted into `y.tab.h`, so `Value` is visible inside `lex.l` — you do not declare it again in the lexer.
- `%code { }` (no qualifier) is emitted **after** `YYSTYPE` is defined, making `Value` safe to use in helper functions. If you put helpers in `%{ %}` instead, you will get "unknown type name 'Value'" compile errors.
- The `!` operator has the highest precedence and it is right associative.

---

## Submission

Submit exactly **two files** from your local Moodle login:
- `lex.l` and `yacc.y`
- zip both of them as `A2.zip`. If you use different names, autograder will discard your submission and you will not get any marks.
- Do **not** submit `driver.c`, `Makefile`, or any generated files. You will not any marks then.