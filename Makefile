all: pup
pup: amalgamate.tcl src/toplevel.tcl src/interp.tcl src/builtins.tcl src/lexer.tcl src/pp.tcl
	./amalgamate.tcl $@ src/toplevel.tcl
	chmod +x $@
repl:
	@{ cd src/; jimsh toplevel.tcl; }
clean:
	rm -f pup

.PHONY: repl clean all

