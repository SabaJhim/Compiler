# C-Subset Compiler → 8086 Assembly

A compiler for a subset of C that generates 8086 assembly. Written in C++ with Flex and Bison
for the Compiler Sessional (CSE 310) at BUET, July 2023 term.

```
C source → Lexer (Flex) → Parser (Bison) → Semantic analysis → Intermediate code → 8086 assembly
                                ↑                    ↑
                          Symbol table (scoped, hash-based)
```

## What it supports

- Types: `int`, `float`, `void`; global and local variables; 1-D arrays
- Functions with parameters and return values
- `if` / `else`, `for`, `while`, `return`
- Arithmetic, relational and logical operators, `++` / `--`
- `println(x)` for output

Semantic checks report errors with line numbers: undeclared or redeclared variables and
functions, too few or too many arguments, argument type mismatch, non-integer array index or
modulus operand, and `void` used in an expression. It also warns about float-to-int data loss
and division by zero.

## Repository layout

| Folder | Stage |
|---|---|
| `Symbol_Table/` | Scoped symbol table (hash table per scope, enter/exit scope) |
| `Lexical_Analyzer/` | Flex scanner: tokens, comments, strings, lexical errors |
| `Syntax_Analyzer/` | Bison grammar, parse tree, semantic checks |
| `ICG/` | **Complete compiler:** everything above plus 8086 code generation |

## Build and run

Needs `flex`, `bison` and `g++` (Linux or WSL).

```bash
cd ICG
bash simplecalc.sh Test_Cases/test1_i.c
```

Outputs, written to the current folder:

- `code.asm`: generated 8086 assembly (runs in EMU8086 or MASM)
- `parsetree.txt`: parse tree
- `log.txt`: tokens and grammar rules matched
- `error.txt`: semantic errors with line numbers

`ICG/Test_Cases/` has 7 test programs (arithmetic, loops, functions, arrays).

## Example

Input:

```c
int i, j;
int main() {
    i = 1;
    println(i);
    j = 5 + 8;
    println(j);
}
```

Generated assembly (excerpt):

```asm
L1:
    MOV AX, 1
    PUSH AX
    POP AX
    MOV i, AX
L2:
    MOV AX, i
    CALL print_output
    CALL new_line
L3:
    MOV AX, 5
    PUSH AX
    POP AX
    MOV BX, AX
    MOV AX, 8
    PUSH AX
    POP AX
    ADD AX, BX
    PUSH AX
    POP AX
    MOV j, AX
```
