# root.many

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Repeats until maximum or ordinary failure. Commits the index only after a successful element; separator plus failed element is rolled back logically.

## Declaration

```zig
pub fn many(comptime parser: anytype, comptime options: ManyOptions) Parser(Many(parser, options))
```

Source: `mecha.zig:236` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

With collect=true the caller owns the returned slice. The internal list is freed on failure but nested allocations are not. Failure below min reports the last committed index. No zero-progress guard; use consuming elements or a finite bound.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn many(comptime parser: anytype, comptime options: ManyOptions) Parser(Many(parser, options)) {
    const ElementParser = @TypeOf(parser);
    const Element = ParserResult(ElementParser);
    const Res = Result(Many(parser, options));
    typecheckParser(ElementParser);

    return .{ .parse = struct {
        fn parse(allocator: mem.Allocator, str: []const u8) Error!Res {
            var res = if (options.collect)
                try std.ArrayListUnmanaged(Element).initCapacity(allocator, options.min)
            else {};
            defer if (options.collect) res.deinit(allocator);

            var index: usize = 0;
            var i: usize = 0;
            while (i < options.max) : (i += 1) {
                var curr = index;
                if (i != 0) {
                    const sep = try options.separator.parse(allocator, str[curr..]);
                    curr += sep.index;

                    switch (sep.value) {
                        .ok => {},
                        .err => break,
                    }
                }

                const r = try parser.parse(allocator, str[curr..]);
                curr += r.index;

                switch (r.value) {
                    .ok => |value| {
                        if (options.collect)
                            try res.append(allocator, value);
                    },
                    .err => break,
                }

                index = curr;
            }

            if (i < options.min)
                return Res.err(index);

            const value = if (options.collect)
                try res.toOwnedSlice(allocator)
            else
                str[0..index];

            return Res.ok(index, value);
        }
    }.parse };
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "many" {
    const fa = testing.failing_allocator;

    const p1 = comptime string("ab")
        .many(.{ .collect = false });
    try expectOk([]const u8, 0, "", try p1.parse(fa, ""));
    try expectOk([]const u8, 0, "", try p1.parse(fa, "a"));
    try expectOk([]const u8, 2, "ab", try p1.parse(fa, "ab"));
    try expectOk([]const u8, 2, "ab", try p1.parse(fa, "aba"));
    try expectOk([]const u8, 4, "abab", try p1.parse(fa, "abab"));
    try expectOk([]const u8, 4, "abab", try p1.parse(fa, "ababa"));
    try expectOk([]const u8, 6, "ababab", try p1.parse(fa, "ababab"));

    const p2 = comptime string("ab")
        .many(.{ .collect = false, .min = 1, .max = 2 });
    try expectErr([]const u8, 0, try p2.parse(fa, ""));
    try expectErr([]const u8, 0, try p2.parse(fa, "a"));
    try expectOk([]const u8, 2, "ab", try p2.parse(fa, "ab"));
    try expectOk([]const u8, 2, "ab", try p2.parse(fa, "aba"));
    try expectOk([]const u8, 4, "abab", try p2.parse(fa, "abab"));
    try expectOk([]const u8, 4, "abab", try p2.parse(fa, "ababa"));
    try expectOk([]const u8, 4, "abab", try p2.parse(fa, "ababab"));

    const p3 = comptime string("ab")
        .many(.{ .collect = false, .separator = discard(ascii.char(',')) });
    try expectOk([]const u8, 0, "", try p3.parse(fa, ""));
    try expectOk([]const u8, 0, "", try p3.parse(fa, "a"));
    try expectOk([]const u8, 2, "ab", try p3.parse(fa, "aba"));
    try expectOk([]const u8, 2, "ab", try p3.parse(fa, "abab"));
    try expectOk([]const u8, 5, "ab,ab", try p3.parse(fa, "ab,ab"));
    try expectOk([]const u8, 5, "ab,ab", try p3.parse(fa, "ab,ab,"));

    const p4 = comptime utf8.char(0x100)
        .many(.{ .collect = false });
    try expectOk([]const u8, 6, "ĀĀĀ", try p4.parse(fa, "ĀĀĀāāā"));

    const a = testing.allocator;

    const p5 = comptime utf8.range(0x100, 0x100).many(.{});
    const res = try p5.parse(a, "ĀĀĀāāā");
    defer a.free(res.value.ok);

    var expect = [_]u21{ 'Ā', 'Ā', 'Ā' };
    try expectOk([]u21, 6, &expect, res);

    const p6 = comptime utf8.range(0x100, 0x100).many(.{ .collect = true, .min = 1 });
    try expectErr([]u21, 0, try p6.parse(a, ""));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Repetition, separators and progress](../../practical/repetition.md).

- Practical guide: [Allocation and ownership in composed grammars](../../practical/ownership.md).
