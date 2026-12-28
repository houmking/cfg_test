CC ?= cc
FLEX ?= flex
BISON ?= bison
CFLAGS ?= -O2 -Wall -Wextra

.PHONY: all clean
all: sample_calculator

sample_calculator: bison.y flex2.l
	$(BISON) -d -Wall -Werror=conflicts-sr -Werror=conflicts-rr bison.y
	$(FLEX) flex2.l
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) -o $@ bison.tab.c lex.yy.c $(LDLIBS)

lexer_test: flex.l
	$(FLEX) -o lexer.yy.c flex.l
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) -o $@ lexer.yy.c $(LDLIBS)

clean:
	$(RM) bison.tab.c bison.tab.h lex.yy.c lexer.yy.c sample_calculator lexer_test
