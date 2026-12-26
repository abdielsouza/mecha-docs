# root.rest

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Returns the entire supplied slice, with index equal to its byte length.

## Declaration

```zig
pub const rest
```

Source: `mecha.zig:121` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Borrowed input, no allocation. Empty input succeeds with index zero.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub const rest = Parser([]const u8){ .parse = struct {
    const Res = Result([]const u8);
    fn parse(_: mem.Allocator, str: []const u8) Error!Res {
        return Res.ok(str.len, str);
    }
}.parse };
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "rest" {
    const fa = testing.failing_allocator;
    try expectOk([]const u8, 0, "", try rest.parse(fa, ""));
    try expectOk([]const u8, 1, "a", try rest.parse(fa, "a"));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Prefix recognition and complete inputs](../../practical/prefix-and-completion.md).
