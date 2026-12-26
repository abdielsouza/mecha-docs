# Grammar and scope

The language is a deliberately small scannerless syntax, not Zig or a compiler. Whitespace is ASCII; comments, strings, comparison operators, else, loops and type checking are out of scope.

```text
program   := WS statement* EOF
statement := binding | returning | conditional | function
binding   := 'let' WS+ name '=' expression ';'
returning := 'return' WS+ expression ';'
conditional := 'if' WS+ expression block
function  := 'fn' WS+ name '(' (name (',' name)*)? ')' block
block     := '{' statement* '}'
expression := product (('+' | '-') product)*
product   := unary (('*' | '/') unary)*
unary     := '-' unary | atom
atom      := call | name | integer | '(' expression ')'
call      := name '(' (expression (',' expression)*)? ')'
```
Tokens consume trailing whitespace; the entry points consume leading whitespace. Keywords require at least one whitespace byte. Empty programs and blocks are accepted. Function declarations are syntactically allowed inside blocks; return outside a function is not rejected until a future semantic pass.

Exercise: decide whether empty programs should be valid, then change the minimum repetition count and test both policies.

[Handbook index](index.md) · [Complete example](/examples/language.zig)
