# root.eos

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Succeeds with void only when input is empty; otherwise fails at zero.

## Declaration

```zig
pub const eos
```

Source: `mecha.zig:103` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Append to a sequence to require full input consumption.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub const eos = Parser(void){ .parse = struct {
    const Res = Result(void);
    fn parse(_: mem.Allocator, str: []const u8) Error!Res {
        if (str.len != 0)
            return Res.err(0);
        return Res.ok(0, {});
    }
}.parse };
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "eos" {
    const fa = testing.failing_allocator;
    try expectOk(void, 0, {}, try eos.parse(fa, ""));
    try expectOk(void, 0, {}, try eos.parse(fa, ""));
    try expectErr(void, 0, try eos.parse(fa, "a"));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Prefix recognition and complete inputs](../../practical/prefix-and-completion.md).
