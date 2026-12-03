#!/bin/bash
# Build the compiler and run it on a C file.
# Usage: bash simplecalc.sh Test_Cases/test1_i.c
set -e
yacc -d -y 2005030.y
g++ -w -c -o y.o y.tab.c
flex 2005030.l
g++ -w -c -o l.o lex.yy.c
g++ y.o l.o -lfl -o simplecalc
./simplecalc "${1:-input.c}" > /dev/null
echo "Done: code.asm (8086 assembly), parsetree.txt, log.txt, error.txt"
