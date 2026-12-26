# Prefix recognition and complete inputs

All parser snippets use `const m = @import("mecha");` and, where needed, `const std = @import("std");`. Results below are derived from the pinned implementation, not executed measurements.

A parser recognizes a prefix unless its grammar explicitly requires the end of input. `string` returns the configured literal, whereas `rest` returns the remaining input slice. `noop` succeeds without consuming anything.

```zig
const prefix = m.string("let");
const full = m.combine(.{ prefix, m.eos });
```

| Input | Prefix | Full |
|---|---|---|
| `let` | ok(3, "let") | ok(3, "let") |
| `letter` | ok(3, "let") | err(3) |
| `le` | err(0) | err(0) |

Use complete parsers at file or message boundaries, not indiscriminately inside reusable grammar rules. An empty literal is nullable; do not repeat it without a finite bound.

## Related API

[string](../api/root/string.md) · [eos](../api/root/eos.md) · [rest](../api/root/rest.md) · [noop](../api/root/noop.md)
