%option noyywrap noinput nounput
%{
#include <stdio.h>

enum yytokentype {
    SENTENCE = 258,
    IF,
    ELSE,
    EOL,
    INVALID
};
%}

%%
"if"        { return IF; }
"else"      { return ELSE; }
[a-zA-Z]+   { return SENTENCE; }
\n          { return EOL; }
[ \t\r]+    { /* Ignore whitespace. */ }
.           { return INVALID; }
%%

int main(void)
{
    int tok;
    int had_error = 0;

    while ((tok = yylex()) != 0) {
        if (tok == SENTENCE)
            printf("%d = %s\n", tok, yytext);
        else if (tok == INVALID) {
            fprintf(stderr, "invalid token: %s\n", yytext);
            had_error = 1;
        } else
            printf("%d\n", tok);
    }

    return had_error;
}
