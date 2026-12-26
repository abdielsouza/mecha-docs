# Numeric tokens and range checking

All parser snippets use `const m = @import("mecha");` and, where needed, `const std = @import("std");`. Results below are derived from the pinned implementation, not executed measurements.

```zig
const prefix = m.int(u8, .{});
const strict = m.combine(.{ m.intToken(.{}).convert(m.toInt(u8, 10)), m.eos });
```

| Input | prefix | strict |
|---|---|---|
| `255` | ok(3, 255) | ok(3, 255) |
| `256` | ok(2, 25) | err(0) |
| `12x` | ok(2, 12) | err(2) |
| `+` | err(0) | err(0) |

`int` stops before an overflowing digit after a valid prefix. `intToken` recognizes the lexical form without checking the destination integer range. Conversion rejects overflow and resets conversion failure to offset zero. Keep the bases of token recognition and conversion consistent. `max_digits` limits recognition, not the validity of trailing input. For a language lexer, enforce a delimiter appropriate to the grammar instead of eos.

## Related API

[int](../api/root/int.md) · [intToken](../api/root/intToken.md) · [IntOptions](../api/root/IntOptions.md) · [convert](../api/root/convert.md) · [toInt](../api/root/toInt.md)
