# root.recursiveRef

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

Creates a thread-local memo table keyed by input pointer, seeds a mismatch, and repeatedly evaluates the inner parser while its index grows.

## Declaration

```zig
pub fn recursiveRef(comptime func: anytype) ReturnType(@TypeOf(func))
```

Source: `mecha.zig:1241` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Requires allocator; call the wrapper as the entry point. Memo entries compare indexes, not success tags; zero-width success cannot replace the initial seed. Avoid reentrant unrelated input, and use arena allocation for speculative values. Not a guarantee of linear time.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn recursiveRef(comptime func: anytype) ReturnType(@TypeOf(func)) {
    const T = ParserResult(ReturnType(@TypeOf(func)));
    const Res = Result(T);

    return struct {
        threadlocal var memo: std.AutoArrayHashMapUnmanaged(usize, Res) = .empty;

        const parser = Parser(T){ .parse = parse };
        const innerParser = func(parser);

        fn parse(allocator: mem.Allocator, str: []const u8) Error!Res {
            const key: usize = @intFromPtr(str.ptr);
            const entry = try memo.getOrPut(allocator, key);
            if (entry.found_existing)
                return entry.value_ptr.*;

            entry.value_ptr.* = Res.err(0);
            defer {
                if (entry.index == 0) {
                    memo.deinit(allocator);
                    memo = .empty;
                }
            }

            while (true) {
                const res = try innerParser.parse(allocator, str);

                const p = &memo.values()[entry.index];
                if (res.index <= p.index)
                    break;

                p.* = res;
            }

            return memo.values()[entry.index];
        }
    }.parser;
}
```

## Upstream test example

This excerpt uses the names in its original module scope. Run the upstream test suite rather than pasting it into an unrelated file without imports.

```zig
test "recursiveRef" {
    const a = testing.allocator;
    const Scope = struct {
        const num = oneOf(.{ ascii.char('0'), ascii.char('1') }).discard();
        const expr = recursiveRef(struct {
            fn f(comptime _expr: anytype) Parser(void) {
                return oneOf(.{
                    combine(.{ _expr, ascii.char('+').discard(), num }).discard(),
                    num,
                });
            }
        }.f);
    };
    const start = Scope.expr;
    try expectOk(void, 5, {}, try start.parse(a, "1+0+1"));
    try expectOk(void, 3, {}, try start.parse(a, "1+0"));
    try expectOk(void, 1, {}, try start.parse(a, "1"));
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
