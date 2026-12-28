%{
#include <stdio.h>

int yylex(void);
void yyerror(const char *s);

static int had_error;
%}

%define parse.error verbose
%expect 0
%token SENTENCE "sentence"
%token IF "if" ELSE "else"
%token EOL "end of line"
%token INVALID "invalid token"

%%

input:
    lines
    | lines statements { puts("true"); }
    ;

lines:
    %empty
    | lines EOL
    | lines statements EOL { puts("true"); }
    | lines error EOL { yyerrok; }
    ;

statements:
    statement
    | statements statement
    ;

statement:
    matched
    | unmatched
    ;

matched:
    SENTENCE
    | IF matched ELSE matched
    ;

/* An else belongs to the nearest if that does not already have one. */
unmatched:
    IF statement
    | IF matched ELSE unmatched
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
