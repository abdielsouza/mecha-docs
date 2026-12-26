# Scannerless lexical rules

`tok` combines a value parser with discarded whitespace. Because `combine` removes void results, its output remains the original type. `punct` discards both the character and whitespace. `keyword` requires whitespace rather than using a lookahead primitive.

| Input | Rule | Expected result |
|---|---|---|
| `abc_2 ` | name | borrowed `abc_2`, index 6 |
| `if ` | name | failure, conversion offset 0 |
| `ifx` | name | success |
| `-42` | number | failure; unary handles minus |
| `42 ` | number | integer 42, index 3 |

`asStr` captures the consumed identifier bytes before whitespace is parsed. `convert(checkName)` rejects reserved words. `intToken` with `parse_sign = false` separates syntax of negation from integer conversion. Consequently the magnitude of the minimum signed i64 cannot be parsed by this grammar; a wider literal representation would be needed to support it.

See [ASCII](../api/index.md) and [numeric tokens](../practical/numeric-tokens.md).

[Handbook index](index.md) · [Complete example](/examples/language.zig)
