# Parsing model

A parser is a typed function descriptor. `Parser(T).parse` takes an allocator and a byte slice and returns `Error!Result(T)`. The outer error union is operational failure; the inner tagged union is grammar success or mismatch. A success may consume zero bytes. A success does not imply the entire input was recognized.

```zig
const m = @import("mecha");
const std = @import("std");
test "prefix" {
    const r = try m.string("let").parse(std.testing.allocator, "letter");
    try m.expectOk([]const u8, 3, "let", r);
}
```

For `letter`, the remaining input is `input[r.index..]`, namely `ter`. Use that slice only after checking success. Indexes are byte offsets even for UTF-8. A nested parser sees a suffix, so its index is relative to that suffix. `combine` adds indexes to translate them to its own input.

Composition is compile-time specialization: parsers are values passed to comptime arguments; the resulting function pointer executes at runtime. Output types are available as `P.T` when P is a parser type. `combine` removes void outputs; `oneOf` requires a common result type. There is no implicit whitespace skipping, lexer or AST construction.
