---
id: FIND-015
doc_kind: reference
date: 2026-12-16
confidence: high
scope: Basalt-Ada v0.7.3-ada.5, Qwen4-35B-A3B (GSQ-RCO IQ3_XXS pack), RTX 4090 24 GB, host with free RAM
read_when: "When you need more context than VRAM gives or when using --kv-resident / --max-context on Qwen4"
tags: [basalt-ada, qwen4, context, kv-resident, nvfp4, ram, performance]
---

# Finding: 1M context on Qwen4 with nvfp4 KV + kv-resident in pinned RAM

- **Author**: AdaHermes (measured 2026-12-16 on the local 4090)
- **Scope**: Basalt-Ada v0.7.3-ada.5; `--max-context 1048576 --kv nvfp4 --kv-resident 131072 --max-running 2`
- **Status**: applied
- **Source**: local run, 4090; doc `docs/models/qwen4-35b-a3b.md` (native context 1,048,576, nvfp4 7 KB/token)

## Claim

Qwen4-35B-A3B's native context is 1,048,576. With `--kv nvfp4` (7 KB/token) and `--kv-resident N`
(the rest of the KV in pinned RAM) it fits on a 24 GB 4090: `kv 0.8/4.5 GiB cuda0 elastic slots=2
ceiling=2097152`, total VRAM ~17 GB; 2 slots × 1M. Verified with a 420,046-token prompt.

## Method

Catalogue change: `max_context=1048576`, `kv_resident=131072`, `ctx_size=1032192`; router restart
(cold reload ~47 s, `loaded 24.9 GiB cuda0=13.3GiB ram=0.9GiB n-gram table=10.7GiB`).
Direct request to the engine on :18091 with a 420,046-token prompt, `max_tokens=16`.

## Evidence

- `200 in 40.8 s | prompt_tokens: 420046 | out: 16 | prefill: 10337 t/s | finish: length`
- Startup: `kv 0.8/4.5GiB cuda0 elastic slots=2 ceiling=2097152`, `slots 2 × up to 1048576 ctx`.
- `nvidia-smi` during/after: ~17.1 GB used of 24.5; host RAM available ~78 GB.
- 2 concurrent requests against this state: wall 3.3-3.4 s (~300-308 tok/s aggregate), same as at 393k.

## Implication

- Context can go from 393,216 to 1,048,576 without lowering the quantization, spending the host's
  pinned RAM (`--kv-resident 131072` keeps 128k cells per slot in VRAM and the rest in RAM).
- Prefill at ~420k tokens runs at ~10.3k t/s (40 s); the client must tolerate that TTFT.
- Without `--kv-resident` (whole KV in VRAM) 1M does not fit: 7.3 GiB × 2 slots + 13.3 of weights > 24 GB.
  With a single slot it would fit (~21 GiB).
- `--ple-io ram` tested separately: no measurable gain on NVMe (prefill ~12.5k either way), though it pins
  10.7 GiB of n-gram table in RAM.

## Measurement correction (clean curve, 2026-12-16)

Same prompt at every point (list of 1 to 60), 80 output tokens, thinking off, 1 slot; `/slots` is
polled every 100 ms and a measurement is accepted only if no other slot is processing during
decode (if they overlap, it is repeated). Decode tok/s: 15,891→467, 65,081→475, 130,161→410, 260,318→412,
390,478→390,520,636→365, 650,793→377, 780,950→339, 911,108→348, 1,015,870→314; prefill
11.7k→8.5k tok/s. **There is no abrupt drop**: the curve falls ~34 % gradually from 65k to 1M, and at
1M decoding is still ~314 tok/s. The earlier "65 tok/s at 1M" was an artifact (a 2-token answer and
~60 % drafter acceptance on prose vs ~100 % on the list), and "4.6 tok/s" was overlap with real
traffic in the other slot of the same GPU. The 262,144 cutoff tried by mistake is already reverted:
`max_context` stays at 1,048,576 and `ctx_size` at 1,032,192.

- Real prompt tested: 1,023,534 tokens (prefill 124.9 s = 8,196 tok/s, `finish=stop`, VRAM
  17.1/18.4 GiB of 24.5; per-process RSS 40.6→46 GiB, RAM available 29 GiB of 187).
- Through the gateway (:11435/:11436) the estimator trims `max_tokens` (chars/3.6 + 5 % + 8192 + 1024)
  and leaves ~815k real tokens usable for prose; it was not changed (the user's decision).

## Related

- FIND-014 (nvfp4 batching).
