%{
#include <limits.h>
#include <stdio.h>

int yylex(void);
void yyerror(const char *s);

static int had_error;
%}

%define parse.error verbose
%expect 0
%token NUMBER "number"
%token ADD "+" MUL "*" OP "(" CP ")"
%token EOL "end of line"
%token INVALID "invalid token or number out of range"

%%

input:
    lines
    | lines exp { printf("=%d\n", $2); }
    ;

lines:
    %empty
    | lines EOL
    | lines exp EOL { printf("=%d\n", $2); }
    | lines error EOL { yyerrok; }
    ;

exp:
    factor
    | exp ADD factor {
        if ($1 > INT_MAX - $3) {
            yyerror("integer overflow");
            YYERROR;
        }
        $$ = $1 + $3;
    }
    ;

factor:
    term
    | factor MUL term {
        if ($3 != 0 && $1 > INT_MAX / $3) {
            yyerror("integer overflow");
            YYERROR;
        }
        $$ = $1 * $3;
    }
    ;

term:
    NUMBER
    | OP exp CP { $$ = $2; }
    ;

%%

int main(void)
{
    int result = yyparse();

    return result != 0 || had_error;
}

void yyerror(const char *s)
{
    had_error = 1;
    fprintf(stderr, "error: %s\n", s);
}
