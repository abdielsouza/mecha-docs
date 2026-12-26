# root.inspect

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Calls onEnter, then child, then onExit with input, result and state. Returns child result unchanged.

## Declaration

```zig
pub fn inspect(
    comptime parser: anytype,
    comptime State: type,
    comptime inspector: Inspector(ParserResult(@TypeOf(parser)), State),
) Parser(ParserResult(@TypeOf(parser)))
```

Source: `mecha.zig:516` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

onExit is skipped on outer error because of try. Backtracking can repeat callbacks; do not assume exactly-once side effects.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn inspect(
    comptime parser: anytype,
    comptime State: type,
    comptime inspector: Inspector(ParserResult(@TypeOf(parser)), State),
) Parser(ParserResult(@TypeOf(parser))) {
    const Res = Result(ParserResult(@TypeOf(parser)));
    return .{ .parse = struct {
        fn parse(allocator: mem.Allocator, src: []const u8) Error!Res {
            const state = if (inspector.onEnter) |onEnter|
                onEnter(src)
            else {};
            const res = try parser.parse(allocator, src);
            if (inspector.onExit) |onExit| {
                onExit(src, res, state);
            }
            return res;
        }
    }.parse };
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "inspect" {
    const fa = testing.failing_allocator;

    const CountingInspector = struct {
        var enter_count: usize = 0;
        var success_count: usize = 0;
        var failure_count: usize = 0;

        fn get(comptime T: type) Inspector(T, void) {
            const Functions = struct {
                fn onEnter(_: []const u8) void {
                    enter_count += 1;
                }

                fn onExit(_: []const u8, res: Result(T), _: void) void {
                    switch (res.value) {
                        .ok => success_count += 1,
                        .err => failure_count += 1,
                    }
                }
            };
            return .{
                .onEnter = Functions.onEnter,
                .onExit = Functions.onExit,
            };
        }
    };

    const p1 = comptime ascii.char('a').inspect(void, CountingInspector.get(u8));
    try expectOk(u8, 1, 'a', try p1.parse(fa, "a"));
    try expectOk(u8, 1, 'a', try p1.parse(fa, "aa"));
    try expectErr(u8, 0, try p1.parse(fa, "b"));

    try testing.expectEqual(3, CountingInspector.enter_count);
    try testing.expectEqual(2, CountingInspector.success_count);
    try testing.expectEqual(1, CountingInspector.failure_count);

    // Inspect handler without onEnter
    const CountingInspectorNoEnter = struct {
        var success_count: usize = 0;
        var failure_count: usize = 0;

        fn get(comptime T: type) Inspector(T, void) {
            const Functions = struct {
                fn onExit(_: []const u8, res: Result(T), _: void) void {
                    switch (res.value) {
                        .ok => success_count += 1,
                        .err => failure_count += 1,
                    }
                }
            };
            return .{
                .onEnter = null,
                .onExit = Functions.onExit,
            };
        }
    };
    const p2 = comptime ascii.char('a').inspect(void, CountingInspectorNoEnter.get(u8));
    try expectOk(u8, 1, 'a', try p2.parse(fa, "a"));
    try expectErr(u8, 0, try p2.parse(fa, "b"));
    try testing.expectEqual(1, CountingInspectorNoEnter.success_count);
    try testing.expectEqual(1, CountingInspectorNoEnter.failure_count);

    // Usage for State
    const CountParsedBytesInspector = struct {
        var total_parsed: usize = 0;

        fn get(comptime T: type) Inspector(T, usize) {
            const Functions = struct {
                fn onEnter(src: []const u8) usize {
                    return src.len;
                }

                fn onExit(_: []const u8, res: Result(T), state: usize) void {
                    switch (res.value) {
                        .ok => total_parsed += state,
                        .err => {},
                    }
                }
            };
            return .{
                .onEnter = Functions.onEnter,
                .onExit = Functions.onExit,
            };
        }
    };
    const p3 = comptime ascii.char('a').inspect(usize, CountParsedBytesInspector.get(u8));
    try expectOk(u8, 1, 'a', try p3.parse(fa, "a"));
    try expectOk(u8, 1, 'a', try p3.parse(fa, "aa"));
    try expectErr(u8, 0, try p3.parse(fa, "b"));
    try testing.expectEqual(3, CountParsedBytesInspector.total_parsed);
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
