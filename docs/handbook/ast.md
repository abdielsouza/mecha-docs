# AST representation and allocation

The `Expr` and `Stmt` tagged unions distinguish syntax categories. Recursive children are pointers, not inline values. Lists are slices of pointers allocated by collecting repetition.

```text
let x = 2 + 3 * 4;
Binding(name="x")
  Binary(+)
    Integer(2)
    Binary(*)
      Integer(3)
      Integer(4)
```

Use `convert` for allocating nodes: unlike `map`, it receives an allocator and can propagate allocation failure. `node` and `stmt` allocate exactly one union value per invocation. Tuple positions in conversion callbacks follow the non-void outputs of `combine`. `map(toStruct(Tail))` turns a two-element tuple into a named operator record without allocation.

Keep the arena alive for every AST consumer. Names borrow the input, which must also outlive the AST. An arena reclaims abandoned nodes from failed alternatives at the end of the parse; it does not roll back allocations at each failed alternative. Never free an individual arena node as if it were independently owned.

Exercise: add a source span field. A wrapper must capture the starting position externally or derive it from the original input; `Result.index` is relative to the current slice, not an absolute offset.

[Handbook index](index.md) · [Complete example](/examples/language.zig)
