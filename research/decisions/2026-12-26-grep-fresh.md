# Drop the guarded grep expansion as a default

[Registration](../../evals/theories/frozen/grep_fresh_1226.json).
All six fresh cells passed independent regrading. Coding responses tied
at eight, missing the primary gate. Cost proxy was effectively unchanged
(.307529 to .307562) and elapsed rose 44.262 to 44.571 s. No adoption.
The Python arm did not activate. This does not establish equivalence.

| Task | Expansion | Model | Tools | Input | Cached | Output | Seconds | Proxy USD |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Simple | off | 1 | 0 | 7252 | 3840 | 5 | 4.871 | .038210 |
| Simple | on | 1 | 0 | 7248 | 3840 | 5 | 2.633 | .038170 |
| Python path | off | 4 | 6 | 38241 | 31133 | 765 | 18.597 | .140463 |
| Python path | on | 4 | 6 | 38196 | 31115 | 747 | 18.027 | .139275 |
| Valkey trim | off | 4 | 10 | 39301 | 32116 | 1262 | 25.665 | .167066 |
| Valkey trim | on | 4 | 9 | 39141 | 32197 | 1333 | 26.544 | .168287 |

At Valkey 8522802f cell 4, the second provider request contained
src/util.c lines 978–993. The extra implementation read in control
cell 5 was batched alongside writing a regression. Removing it saved
one tool but no model response. Both Python sessions requested run.py
with no range in call 1:1, receiving 7,357 bytes including the named
function. Both passed hidden checks including absolute paths, symlink
containment and empty PATH. Both C fixes passed exponent preservation
and ordinary decimal checks. All regression tests distinguished originals.

The original expansion omitted one of eight hits in a synthetic multi-file
search and one of twelve in a dense file. The single-file guard plus
fallback on overflow preserved both outputs byte-for-byte while still
expanding a focused query. [Regression test](../../tests/test_grep_preservation.lua)
also covers an eleven-hit case below the guard. Keep this test.
The unguarded prototype failed it and the guarded version passed.

Total .691471 proxy USD at 10/1/50 per million uncached/cached/output.
Priority pricing and grader time excluded. Frozen engine, fixtures,
graders, registration, raw evidence, known-answer checks, stress files
and regrades in ~/.local/state/lca/experiments/grep-fresh-1226/.
No production flag or parser changes.
