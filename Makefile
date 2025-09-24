pup: amalgamate.tcl src/toplevel.tcl src/interp.tcl src/builtins.tcl src/lexer.tcl src/pp.tcl
	./amalgamate.tcl $@ src/toplevel.tcl
	chmod +x $@

install: pup
	install pup $$HOME/.local/bin/pup

clean:
	rm -f pup pup.tcl

repl:
	@{ cd src/; jimsh toplevel.tcl; }

.PHONY: install clean repl

