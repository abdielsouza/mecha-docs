# Statements, blocks and functions

All statement alternatives return `*Stmt`. This is essential for `oneOf`, which uses the first parser's output type. `block` collects statements and discards braces. A function combines its name, parameter list and body; punctuation contributes no tuple fields.

```text
fn f(x) { if x { return g(x, 2); } return -x; }
Function f [x]
  Conditional(Name x)
    Return(Call g [Name x, Integer 2])
  Return(Unary - Name x)
```

The call alternative precedes the bare name alternative. Reversing them would accept the name prefix and leave the opening parenthesis unconsumed. An invalid call may still fall back to a name, but full expression parsing or statement delimiters reject the remainder.

A trailing comma is not accepted: collecting repetition can roll back a separator when the next element fails, leaving that comma for the closing delimiter to reject. Duplicate parameter names are syntactically accepted; a later semantic pass must reject them if desired.

Exercise: add an optional else block. Normalize the optional result to a nullable slice and update the conditional AST, then test nested if statements.

[Handbook index](index.md) · [Complete example](/examples/language.zig)
