# root.Parser

[API index](../index.md) · [Parsing model](../../guide/model.md)

## Purpose

The parser descriptor is a struct containing a function pointer and the output type `T`. Construction is normally compile-time; parsing is runtime. The allocator is supplied by the caller.

## Declaration

```zig
pub fn Parser(comptime _T: type) type
```

Source: `mecha.zig:18` at the pinned snapshot. Internal helper names in signatures are not public APIs.

## Semantics and usage constraints

Use `Parser(u8)` for a byte parser. Method aliases are free combinators exposed on the descriptor. The `digit` alias refers to a missing root declaration in this snapshot; use `ascii.digit`.

## Implementation walkthrough

The following is the actual declaration from the supplied source, not pseudocode. Use it to verify control flow and type construction.

```zig
pub fn Parser(comptime _T: type) type {
    return struct {
        pub const T = _T;

        parse: *const fn (mem.Allocator, []const u8) Error!Result(T),

        pub const asStr = mecha.asStr;
        pub const convert = mecha.convert;
        pub const digit = mecha.digit;
        pub const discard = mecha.discard;
        pub const many = mecha.many;
        pub const manyN = mecha.manyN;
        pub const mapConst = mecha.mapConst;
        pub const map = mecha.map;
        pub const opt = mecha.opt;
        pub const inspect = mecha.inspect;
    };
}
```

## Related reading

[Memory and ownership](../../guide/memory.md) · [Diagnostics](../../guide/errors.md) · [Composition recipes](../../guide/recipes.md)
