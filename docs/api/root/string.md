# root.string

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Matches a compile-time byte prefix using startsWith. Returns the configured literal, not the input slice.

## Declaration

```zig
pub fn string(comptime str: []const u8) Parser([]const u8)
```

Source: `mecha.zig:135` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

A mismatch reports zero even if some bytes match. Empty literal succeeds without progress. No token boundary check.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn string(comptime str: []const u8) Parser([]const u8) {
    const Res = Result([]const u8);
    return .{ .parse = struct {
        fn parse(_: mem.Allocator, s: []const u8) Error!Res {
            if (!mem.startsWith(u8, s, str))
                return Res.err(0);
            return Res.ok(str.len, str);
        }
    }.parse };
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "string" {
    const fa = testing.failing_allocator;
    const p = string("aa");
    try expectOk([]const u8, 2, "aa", try p.parse(fa, "aa"));
    try expectOk([]const u8, 2, "aa", try p.parse(fa, "aaa"));
    try expectErr([]const u8, 0, try p.parse(fa, "ba"));
    try expectErr([]const u8, 0, try p.parse(fa, ""));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Prefix recognition and complete inputs](../../practical/prefix-and-completion.md).
