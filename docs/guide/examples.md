# Upstream examples

The original examples are preserved verbatim under `examples/` with the upstream license.

- [RGB](/examples/rgb.zig): parses hexadecimal channels using int, manyN and toStruct. The three-digit form expands each nibble; the six-digit alternative is attempted first. Add eos when validating complete color strings. Fixed maximum digit counts are not minimum digit counts; test malformed lengths before relying on this as a strict CSS validator.
- [Math](/examples/math.zig): recursiveRef implements expression and product precedence, atom handles parentheses and numbers. The example evaluates directly to i32, not an AST. It checks full consumption in parseExpression. Arithmetic overflow and division by zero are not converted to grammar errors; whitespace is not generally skipped.
- [JSON](/examples/json.zig): consult the actual current implementation and tests rather than assuming the five-year-old issue describes the current example. The file contains the grammar and its test cases.

For a configuration parser, adapt the declaration tutorial to `identifier '=' value` records with newline separators. Decide explicitly whether comments, duplicate keys, empty values and trailing newlines are accepted. Do not assume those policies are built into Mecha.
