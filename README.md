pup is a small concatenative language running on top of [the Jim Tcl
interpreter](https://jim.tcl.tk/).

## building

since Pup runs on the Jim Tcl interpreter, you\'ll need to have it
installed in order to run it. most, if not all distributions will have
it packaged as `jimtcl`{.verbatim}

after cloning the repository, or downloading it, navigate to its folder.

### if you have `make`:

you can run `make` in your terminal to build the interpreter.

### if you don\'t have `make`:

you can run the following command in your terminal to build the
interpreter.

``` {.bash org-language="sh"}
./amalgamate.sh pup src/toplevel.tcl
```

## usage

the interpreter is both a REPL (read-eval-print-loop) and a script
runner:

### REPL

running it without arguments will drop you into the REPL, where you can
experiment at will:

``` example
$ ./pup
the pup is here! :o3
(press Control-D to say goodbye to it.)

0>
```

the prompt shows you how many items are in the stack, or in the case of
having an incomplete expression, its kind:

``` example
0> "hello!"
1> [ 1 2
[>   3 4 ]
2> 
```

### script runner

giving pup a filepath will instruct it to run its contents, and exit.

``` example
$ cat script.pup
"hello world!\n" type
$ ./pup script.pup
hello world!
```

## reference

TODO...

## a note about engines

previous commits were written primarily for the Tcl/Tk interpreter, with
Jim being a supported engine, but this is no longer the case as of the
commit that adds this message.

the reason for moving to Jim as the only *supported* engine is its
smaller footprint, and features it adds to the language that are (or
will be) used in the implementation of the language (a great example
being garbage collection and lambdas.)
