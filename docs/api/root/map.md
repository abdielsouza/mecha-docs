# root.map

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Applies a callback to successful output and infers output type from its return type.

## Declaration

```zig
pub fn map(
    comptime parser: anytype,
    comptime conv: anytype,
) Parser(ReturnType(@TypeOf(conv)))
```

Source: `mecha.zig:793` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

No allocator argument or error translation. Child mismatch retains index. Use convert for fallible semantic validation.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn map(
    comptime parser: anytype,
    comptime conv: anytype,
) Parser(ReturnType(@TypeOf(conv))) {
    const ConvT = ReturnType(@TypeOf(conv));
    const Res = Result(ConvT);
    typecheckParser(@TypeOf(parser));
    return .{
        .parse = struct {
            fn parse(allocator: mem.Allocator, str: []const u8) Error!Res {
                const res = try parser.parse(allocator, str);
                return switch (res.value) {
                    .err => return Res.err(res.index),
                    .ok => |value| return Res.ok(res.index, conv(value)),
                };
            }
        }.parse,
    };
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "map" {
    const fa = testing.failing_allocator;
    const Point = struct {
        x: usize,
        y: usize,
    };
    const p1 = comptime combine(.{
        int(usize, .{}),
        ascii.char(' ').discard(),
        int(usize, .{}),
    }).map(toStruct(Point));
    try expectOk(Point, 5, .{ .x = 10, .y = 10 }, try p1.parse(fa, "10 10"));
    try expectOk(Point, 5, .{ .x = 20, .y = 20 }, try p1.parse(fa, "20 20aa"));
    try expectErr(Point, 2, try p1.parse(fa, "12"));

    const p2 = comptime combine(.{
        int(usize, .{}),
        ascii.char(' ').discard(),
    }).manyN(2, .{}).map(toStruct(Point));
    try expectOk(Point, 6, .{ .x = 10, .y = 10 }, try p2.parse(fa, "10 10 "));
    try expectOk(Point, 6, .{ .x = 20, .y = 20 }, try p2.parse(fa, "20 20 aa"));
    try expectErr(Point, 2, try p2.parse(fa, "12"));

    const Person = struct {
        name: []const u8,
        age: u32,
    };
    const MessageType = enum {
        point,
        person,
    };
    const Message = union(MessageType) { point: Point, person: Person };
    const p3 = comptime combine(.{
        int(usize, .{}),
        ascii.char(' ').discard(),
        int(usize, .{}),
    }).map(toStruct(Point)).map(unionInit(Message, MessageType.point));
    try expectOk(Message, 5, .{ .point = .{ .x = 20, .y = 20 } }, try p3.parse(fa, "20 20"));

    const p4 = comptime combine(.{
        many(ascii.alphabetic, .{ .min = 1, .collect = false }),
        ascii.char(' ').discard(),
        int(u32, .{}),
    }).map(toStruct(Person)).map(unionInit(Message, MessageType.person));
    const r4 = try p4.parse(fa, "Bob 24");
    try testing.expect(r4.value == .ok);
    try testing.expectEqual(@as(usize, 6), r4.index);
    try testing.expectEqualStrings("Bob", r4.value.ok.person.name);
    try testing.expectEqual(24, r4.value.ok.person.age);

    const Wrapper = struct {
        value: []const u8,
    };
    const wp = comptime string("foo").map(toStruct(Wrapper));
    const wr = try wp.parse(fa, "foo");
    try testing.expect(wr.value == .ok);
    try testing.expectEqualStrings("foo", wr.value.ok.value);
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)

- Practical guide: [Semantic values and source spans](../../practical/values-and-spans.md).
