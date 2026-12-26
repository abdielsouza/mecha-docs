# root.manyN

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Runs the element exactly n times, inserting a void separator between elements. Returns a fixed array.

## Declaration

```zig
pub fn manyN(
    comptime parser: anytype,
    comptime n: usize,
    comptime options: ManyNOptions,
) Parser([n]ParserResult(@TypeOf(parser)))
```

Source: `mecha.zig:163` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

n=0 succeeds without consuming. Failure includes accumulated separator and child indexes. No collection allocation, but children may allocate; partial values are not destroyed.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn manyN(
    comptime parser: anytype,
    comptime n: usize,
    comptime options: ManyNOptions,
) Parser([n]ParserResult(@TypeOf(parser))) {
    const T = @TypeOf(parser);
    const Array = [n]ParserResult(T);
    const Res = Result(Array);
    return .{
        .parse = struct {
            fn parse(allocator: mem.Allocator, str: []const u8) Error!Res {
                var res: Array = undefined;
                var index: usize = 0;
                for (&res, 0..) |*value, i| {
                    if (i != 0) {
                        const sep = try options.separator.parse(allocator, str[index..]);
                        index += sep.index;

                        switch (sep.value) {
                            .err => return Res.err(index),
                            .ok => {},
                        }
                    }

                    const r = try parser.parse(allocator, str[index..]);
                    index += r.index;

                    switch (r.value) {
                        .ok => |v| value.* = v,
                        .err => return Res.err(index),
                    }
                }
                return Res.ok(index, res);
            }
        }.parse,
    };
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "manyN" {
    const fa = testing.failing_allocator;
    const p1 = comptime ascii.range('a', 'b').manyN(3, .{});
    try expectOk([3]u8, 3, "aba".*, try p1.parse(fa, "ababab"));
    const p2 = comptime ascii.range('a', 'b')
        .manyN(3, .{ .separator = discard(ascii.char(',')) });
    try expectOk([3]u8, 5, "aba".*, try p2.parse(fa, "a,b,a,b,a,b"));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Repetition, separators and progress](../../practical/repetition.md).
