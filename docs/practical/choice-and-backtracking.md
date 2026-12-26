# Ordered choice and backtracking

All parser snippets use `const m = @import("mecha");` and, where needed, `const std = @import("std");`. Results below are derived from the pinned implementation, not executed measurements.

`oneOf` tries every alternative against the original suffix until one succeeds. It does not retry a successful choice when a later sibling fails. When all alternatives fail, it reports their maximum error index.

```zig
const short_first = m.oneOf(.{ m.string("a"), m.string("ab") });
const long_first = m.oneOf(.{ m.string("ab"), m.string("a") });
const full = m.combine(.{ short_first, m.eos });
```

| Parser | Input | Result |
|---|---|---|
| short_first | ab | ok(1, "a") |
| long_first | ab | ok(2, "ab") |
| full | ab | err(1) |

```text
ab -> choice -> a succeeds at 1 -> eos sees b -> failure
              (ab alternative is never revisited)
```

Move the end check into each alternative if completion must participate in selection. Unlike `oneOf`, `enumeration` explicitly selects the longest matching enum field name, but still does not enforce a token boundary. Operational errors abort choice rather than trying the next branch.

## Related API

[oneOf](../api/root/oneOf.md) · [combine](../api/root/combine.md) · [enumeration](../api/root/enumeration.md) · [opt](../api/root/opt.md)
