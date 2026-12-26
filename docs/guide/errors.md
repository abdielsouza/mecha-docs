# Diagnostics and failure

| Operation | Ordinary failure index |
|---|---|
| string, ASCII/UTF-8 primitive | zero |
| combine, manyN | accumulated child index |
| oneOf | maximum reported alternative index |
| many below min | last committed index |
| opt | converted to success at zero |
| asStr | reset to zero |
| convert | child index or zero on conversion failure |

Outer errors propagate via try; they are not alternatives. The index is not a guaranteed furthest-examined location. For example a failed literal can report zero after a shared prefix. To produce line/column diagnostics, clamp the reported byte offset to input length and count preceding newline bytes; distinguish byte columns from Unicode display columns. Keep the original source and label grammar boundaries in your application. `inspect` can trace attempts but exit is skipped on outer errors, and speculative attempts can repeat.

Full-input validation: combine the grammar with eos or explicitly check successful index against input.len. A failure at the end of a sequence does not cause oneOf to revisit a previously successful alternative.
