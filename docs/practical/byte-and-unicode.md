# Byte parsers and Unicode code points

All parser snippets use `const m = @import("mecha");` and, where needed, `const std = @import("std");`. Results below are derived from the pinned implementation, not executed measurements.

```zig
const byte = m.ascii.char(0xc3);
const cp = m.utf8.char(0xe9);
const span = cp.asStr();
```

| Input | Parser | Result |
|---|---|---|
| é! | byte | ok(1, 0xc3) |
| é! | cp | ok(2, U+00E9) |
| é! | span | ok(2, "é") |
| truncated C3 byte | cp | err(0) |

Offsets count bytes, not code points or grapheme clusters. ASCII predicates operate on individual bytes; they do not validate UTF-8. UTF-8 wrap decodes one code point before invoking its predicate. Neither module implements Unicode normalization or grapheme segmentation. `ascii.not` consumes one byte on child mismatch; `utf8.not` consumes one valid code point. Neither is zero-width negative lookahead.

## Related API

[asStr](../api/root/asStr.md)
