%option noyywrap noinput nounput
%{
#include "bison.tab.h"
%}

%%
"if"        { return IF; }
"else"      { return ELSE; }
[a-zA-Z]+   { return SENTENCE; }
\n          { return EOL; }
[ \t\r]+    { /* Ignore whitespace. */ }
.           { return INVALID; }
%%
