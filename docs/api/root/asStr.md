# root.asStr

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Replaces successful output with the original input prefix of length index.

## Declaration

```zig
pub fn asStr(comptime parser: anytype) Parser([]const u8)
```

Source: `mecha.zig:631` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Ordinary failure resets index to zero. Does not free discarded child allocations; prefer allocation-free child parsers.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn asStr(comptime parser: anytype) Parser([]const u8) {
    const Res = Result([]const u8);
    typecheckParser(@TypeOf(parser));
    return .{ .parse = struct {
        fn parse(allocator: mem.Allocator, str: []const u8) Error!Res {
            const res = try parser.parse(allocator, str);
            return switch (res.value) {
                .ok => Res.ok(res.index, str[0..res.index]),
                .err => Res.err(0),
            };
        }
    }.parse };
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "asStr" {
    const fa = testing.failing_allocator;
    const p1 = comptime ascii.char('a').asStr();
    try expectOk([]const u8, 1, "a", try p1.parse(fa, "a"));
    try expectOk([]const u8, 1, "a", try p1.parse(fa, "aa"));
    try expectErr([]const u8, 0, try p1.parse(fa, "ba"));

    const p2 = comptime combine(.{
        ascii.range('a', 'b').opt(),
        ascii.range('d', 'e').opt(),
    }).asStr();
    try expectOk([]const u8, 2, "ad", try p2.parse(fa, "ad"));
    try expectOk([]const u8, 1, "a", try p2.parse(fa, "aa"));
    try expectOk([]const u8, 1, "d", try p2.parse(fa, "da"));
    try expectOk([]const u8, 0, "", try p2.parse(fa, "qa"));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Byte parsers and Unicode code points](../../practical/byte-and-unicode.md).

- Practical guide: [Semantic values and source spans](../../practical/values-and-spans.md).

- Practical guide: [Failure offsets and diagnostic policy](../../practical/diagnostics.md).

- Practical guide: [Allocation and ownership in composed grammars](../../practical/ownership.md).
