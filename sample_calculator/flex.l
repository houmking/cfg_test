%option noyywrap noinput nounput
%{
#include <errno.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>

enum yytokentype {
    NUMBER = 258,
    ADD,
    MUL,
    OP,
    CP,
    EOL,
    INVALID
};

static int yylval;
%}

%%
"+"         { return ADD; }
"*"         { return MUL; }
"("         { return OP; }
")"         { return CP; }
[0-9]+      {
                long value;

                errno = 0;
                value = strtol(yytext, NULL, 10);
                if (errno == ERANGE || value > INT_MAX)
                    return INVALID;
                yylval = (int)value;
                return NUMBER;
            }
\n          { return EOL; }
[ \t\r]+    { /* Ignore whitespace. */ }
.           { return INVALID; }
%%

int main(void)
{
    int tok;
    int had_error = 0;

    while ((tok = yylex()) != 0) {
        if (tok == NUMBER)
            printf("%d=%d\n", tok, yylval);
        else if (tok == INVALID) {
            fprintf(stderr, "invalid token or number out of range: %s\n", yytext);
            had_error = 1;
        } else
            printf("%d\n", tok);
    }

    return had_error;
}
