#!/bin/sh
set -eu

cd "$(dirname "$0")"
make -C if_else all lexer_test
make -C sample_calculator all lexer_test

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM

count=0
check()
{
    name=$1
    program=$2
    input=$3
    expected_status=$4
    expected_stdout=$5

    status=0
    printf '%b' "$input" | "$program" >"$tmp/out" 2>"$tmp/err" || status=$?
    if [ "$status" -ne "$expected_status" ]; then
        printf 'FAIL: %s (exit %s, expected %s)\n' "$name" "$status" "$expected_status" >&2
        cat "$tmp/out" "$tmp/err" >&2
        exit 1
    fi

    printf '%b' "$expected_stdout" >"$tmp/expected"
    if ! diff -u "$tmp/expected" "$tmp/out"; then
        printf 'FAIL: %s (stdout)\n' "$name" >&2
        exit 1
    fi

    if [ "$status" -eq 0 ] && [ -s "$tmp/err" ]; then
        printf 'FAIL: %s (unexpected stderr)\n' "$name" >&2
        cat "$tmp/err" >&2
        exit 1
    fi
    if [ "$status" -ne 0 ] && [ ! -s "$tmp/err" ]; then
        printf 'FAIL: %s (missing error message)\n' "$name" >&2
        exit 1
    fi

    count=$((count + 1))
    printf 'PASS: %s\n' "$name"
}

check 'operator precedence' ./sample_calculator/sample_calculator '2+3*4\n' 0 '=14\n'
check 'nested parentheses' ./sample_calculator/sample_calculator '(2+3)*(4+1)\n' 0 '=25\n'
check 'multiple lines and CRLF' ./sample_calculator/sample_calculator '1+2\r\n\n3*4\n' 0 '=3\n=12\n'
check 'no final newline' ./sample_calculator/sample_calculator '7+8' 0 '=15\n'
check 'invalid character and recovery' ./sample_calculator/sample_calculator '1+@2\n3+4\n' 1 '=7\n'
check 'missing operand' ./sample_calculator/sample_calculator '1+\n' 1 ''
check 'invalid number range' ./sample_calculator/sample_calculator '999999999999999999999999999999\n' 1 ''
check 'integer addition overflow (32-bit int)' ./sample_calculator/sample_calculator '2147483647+1\n' 1 ''
check 'integer multiplication overflow (32-bit int)' ./sample_calculator/sample_calculator '100000*100000\n' 1 ''

check 'basic if' ./if_else/if_else 'if hello\n' 0 'true\n'
check 'matched if else' ./if_else/if_else 'if hello else world\n' 0 'true\n'
check 'else binds to nearest if' ./if_else/if_else 'if if hello else world\n' 0 'true\n'
check 'two nested else clauses' ./if_else/if_else 'if if hello else world else bye\n' 0 'true\n'
check 'top-level sequence and EOF' ./if_else/if_else 'hello if world' 0 'true\n'
check 'missing branch' ./if_else/if_else 'if hello else\n' 1 ''
check 'orphan else' ./if_else/if_else 'else hello\n' 1 ''
check 'invalid character and recovery' ./if_else/if_else 'if @hello\nif world\n' 1 'true\n'

check 'calculator standalone lexer' ./sample_calculator/lexer_test '12+3\n' 0 '258=12\n259\n258=3\n263\n'
check 'if standalone lexer' ./if_else/lexer_test 'if hello\n' 0 '259\n258 = hello\n261\n'
check 'calculator invalid standalone token' ./sample_calculator/lexer_test '@' 1 ''
check 'if invalid standalone token' ./if_else/lexer_test '@' 1 ''

printf '\n%d tests passed.\n' "$count"
