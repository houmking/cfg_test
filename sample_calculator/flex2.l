%option noyywrap noinput nounput
%{
#include <errno.h>
#include <limits.h>
#include <stdlib.h>

#include "bison.tab.h"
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
