# Literal contents for new files on Astra 6.3

**Advance to fresh validation. Keep production unchanged.** All six cells passed independent grading and regrading. We confirmed tool activation in all outgoing requests and new-file payloads in the four coding cells. Both arms passed scope checks and hidden C tests. Every regression compiled, caught the original bug and passed on the patch. All checked git diff --check. There were no protocol failures. The original-program failures were expected and all attempts count toward the $1.2217 proxy.

Both coding arms used 13 model responses. Literal creation removed per-line markers and the single follow-up patch on memtoull. That control patch only removed a leading space. Neither sdstrim run edited its new file again. Raw used 22 tools versus 19 (+15.8%), 162,760 input versus 158,048 (+3.0%), and 3,423 generated versus 3,211 (+6.6%). It took 71.806 versus 69.804 seconds (+2.9%). More cached input helped lower estimated cost from $0.59709 to $0.54077 (-9.4%). The registered screen tolerances were met. This is evidence of a simpler model contract, with no established general reduction in work or cost.

Next validation should use fresh paired tasks across languages, including whitespace-sensitive files, literal prefixes and mixed updates. Check older clients and resumed sessions before considering adoption. The previous prompt screens retain their original decisions.

## What changed

[Registration](../../evals/theories/frozen/astra63_raw_1213.json). The earlier updates2 trace at 1:3 created regression.c with a space before the first include. At 1:5 the model removed it and also revised the test. We tested whether literal contents could remove the requirement to prefix every line with a plus and avoid extra edits.

The frozen raw arm changed only create_file in the apply_patch description and the adapter's choice of decoder. Both arms kept the diff field, contextual updates, exclusive creation, linting and final newline handling. The model loses one encoding obligation. The adapter gains a conditional and the existing create parser remains in the frozen tree. A caller using the old convention would write literal plus signs. A production design needs an unambiguous format boundary and compatibility tests. Guessing from the first character would corrupt legitimate input.

We sampled the current LCA source with Astra 6.3, high reasoning and priority service. Seed 6341 put raw first in each pair, which leaves an order effect possible. The Valkey Git fixtures use revision 8522802f. The control and treatment were fresh runs on previously studied tasks. The simple control detects unnecessary work. Preflight exercised both adapters on indentation, literal plus signs, blank lines, overwrite refusal and contextual updates. Mock requests checked the exposed tool contract. Graders accepted known fixes and rejected unchanged fixtures, and distinguished correct and incorrect arithmetic.

Evidence lives under ~/.local/state/lca/experiments/astra63-raw-1213/ with per-cell directories, serialized requests, raw transcripts, grade and regrade files, frozen trees, hashes and raw.json. Input includes cached tokens. The USD estimate uses $10/$1/$50 per million uncached input, cached input and output. Billing may differ. Repairs count subsequent update_file calls to regression.c regardless of purpose. Spaces count newly created files beginning with a space. Markers count required line prefixes in the initial payload.

| Task | Cell | Repairs | Spaces | Markers | Model | Tools | Input | Cached | Output | Seconds | Proxy USD | Tool breakdown |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| simple_prompt | raw0 raw | 0 | 0 | 0 | 1 | 0 | 7631 | 3840 | 5 | 2.42 | 0.042 |  |
| simple_prompt | raw1 base | 0 | 0 | 0 | 1 | 0 | 7615 | 3840 | 5 | 1.86 | 0.04184 |  |
| | Raw minus base | 0 | 0 | 0 | 0 | 0 | 16 | 0 | 0 | 0.56 | 0.00016 | |
| valkey_util | raw2 raw | 0 | 0 | 0 | 7 | 10 | 83193 | 72960 | 1564 | 35.22 | 0.25349 | grep 2, find 2, run 3, read 1, apply_patch 2 |
| valkey_util | raw3 base | 1 | 1 | 48 | 7 | 11 | 86323 | 73856 | 1779 | 39.236 | 0.28748 | grep 3, run 3, read 2, apply_patch 3 |
| | Raw minus base | -1 | -1 | -48 | 0 | -1 | -3130 | -896 | -215 | -4.016 | -0.03399 | |
| valkey_sds | raw4 raw | 0 | 0 | 0 | 6 | 12 | 79567 | 66816 | 1859 | 36.586 | 0.28728 | grep 3, find 1, run 3, read 3, apply_patch 2 |
| valkey_sds | raw5 base | 0 | 0 | 33 | 6 | 8 | 71725 | 53248 | 1432 | 30.568 | 0.30962 | grep 2, run 3, read 1, apply_patch 2 |
| | Raw minus base | 0 | 0 | -33 | 0 | 4 | 7842 | 13568 | 427 | 6.018 | -0.02234 | |
