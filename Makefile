pup-repl.tcl: pup-amalgamate.tcl src/repl.tcl
	echo "#!/usr/bin/env tclsh" > $@
	cat pup-amalgamate.tcl >> $@
	sed 's/^source .*$$//g' src/repl.tcl >> $@
	chmod +x $@

pup-amalgamate.tcl: src/interp.tcl src/builtins.tcl src/lexer.tcl
	cat src/builtins.tcl src/lexer.tcl > $@
	sed 's/^source .*$$//g' src/interp.tcl >> $@

repl:
	@{ cd src/; tclsh repl.tcl; }
clean:
	rm -f pup-amalgamate.tcl pup-repl.tcl

.PHONY: repl clean

