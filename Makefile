AMALG := sed 's/^source \(.*\)$$/\ncat "src\/\1"/e'

all: pup

pup: pup-amalgamate.tcl src/toplevel.tcl
	echo "#!/usr/bin/env tclsh" > $@
	cat pup-amalgamate.tcl >> $@
	sed 's/^source .*$$//g' src/toplevel.tcl >> $@
	chmod +x $@

pup-amalgamate.tcl: src/interp.tcl src/builtins.tcl src/lexer.tcl
	$(AMALG) src/interp.tcl > $@

repl:
	@{ cd src/; tclsh toplevel.tcl; }
clean:
	rm -f pup-amalgamate.tcl pup

.PHONY: repl clean all

