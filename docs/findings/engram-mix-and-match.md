---
id: FIND-003
doc_kind: reference
date: 2026-12-15
confidence: high
scope: GGUF quant of Qwen4-35B-A3B (unsloth) and engram/ folder
read_when: "before swapping a quant's engram table or touching the split header"
tags: [qwen4, engram, gguf, split]
---

# Finding: engram table swap without touching the base quant (mix and match)

- **Author**: Unsloth documentation, verified
- **Scope**: GGUF quant of `unsloth/Qwen4-35B-A3B-GGUF`
- **Status**: reference
- **Source**: https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/blob/main/engram/README.md

## Claim

The engram table can be swapped for another precision without downloading the full quant: the table is the quant's second file and the files in `engram/` are the same table at other precisions.

## Method

Each quant of `unsloth/Qwen4-35B-A3B-GGUF` is two files; the second (`-00002-of-00002.gguf`) contains ONLY the engram table. The files in the `engram/` folder are the same table at other precisions, byte for byte except three integers in the split-numbering header.

Equivalence table (source: Unsloth README):

| Base quant | Bundled table | engram/ equivalent |
|---|---|---|
| UD-IQ1_S .. UD-Q4_K_XL | IQ4_NL | IQ4_NL (identical) |
| UD-Q5_K_S/M/XL | Q5_1 | Q5_1 |
| UD-Q6_K, UD-Q6_K_XL, UD-Q8_K_XL | Q8_0 | Q8_0 |

## Evidence

- Watch out for the split header: llama.cpp validates that `split.no`/`split.count` match the file's position. A file from `engram/` must be stamped as "file 2 of 2" with `set_split.py` (pure Python, no deps) before using it as a quant's second file.
- In our config this is NOT needed: we use `--ple` with the table as a dedicated file (no split), and it works (see `FIND-001`).
- The `engram/` folder uses the `.gguf_file` extension on purpose so model scanners do not pick them up as a quant.

Use in our config:

```bash
llama.cpp-server -m Qwen4-35B-A3B-ATX-8GB-2.9bpw.gguf \
  --ple engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file ...
```

## Implication

The table's precision can be raised or lowered without re-downloading the model; the file from `engram/` is enough and, if it is used as the second file of a split, `set_split.py`.

## Related

- `FIND-001` (Q8_0 table in production)
