# Recursive rules and progress

`ref(exprRef)` delays access to `sum` until runtime. Explicit return types on the reference functions prevent the parser type from depending recursively on its own inferred type. The same technique connects blocks to statements and unary minus to unary expressions.

```text
expression -> sum -> product -> unary -> atom
                                          | '(' expression ')'
                                          | name '(' expression* ')'
```

Each recursive path consumes a delimiter or operator before recurring. Do not replace this grammar with `expression := expression '+' atom | atom` using plain `ref`: that would recurse before consuming input. `recursiveRef` uses memoized growth and is a distinct mechanism; consult the [recursion guide](../guide/recursion.md).

Deep nesting can exhaust the native stack. No recursion limit is implemented here. For untrusted inputs impose an input budget and design a depth-aware parser or iterative alternative before production use.

[Handbook index](index.md) · [Complete example](/examples/language.zig)
