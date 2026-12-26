# Custom parsers

Implement the exact function pointer contract. This example recognizes a single byte if it is an ASCII hexadecimal separator marker (colon).

```zig
const m = @import("mecha");
const std = @import("std");
const colon = m.Parser(u8){ .parse = parseColon };
fn parseColon(_: std.mem.Allocator, input: []const u8) m.Error!m.Result(u8) {
    if (input.len == 0 or input[0] != ':') return m.Result(u8).err(0);
    return m.Result(u8).ok(1, input[0]);
}
```

Invariants: never return an index outside the input; use mismatch for grammar rejection and outer errors for operational failures; document zero-width success; do not retain input beyond its lifetime. A custom combinator can accept a comptime parser, derive its output type from `@TypeOf(parser).T`, and return a new descriptor whose nested function invokes the child. Prefer existing map/convert/inspect when they express the required operation.
