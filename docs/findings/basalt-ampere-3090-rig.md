---
id: FIND-016
doc_kind: reference
date: 2026-12-17
confidence: high
scope: Qwen4-35B-A3B on RTX 3090 (sm_86) with Basalt-Ampere v0.7.2-ampere.1 + GSQ-RCO IQ3_XXS + DFlash2 + --ple-io ram
read_when: "When setting up Basalt on an Ampere (3090) or converting the GSQ-RCO IQ3_XXS GGUF for sm_86, or when you see 'fp8_a8_gemm requires sm_89' / 'mtp: no 8-bit copy of attn_hyper_connection'"
tags: [basalt-ampere, sm_86, 3090, qwen4, gsq-rco, dflash2, ple-io, converter]
---

# Finding: Basalt does run on RTX 3090 with Basalt-Ampere (sm_86); hc8 + DFlash2 + ple-io ram

- **Author**: AdaHermes (deployed and measured 2026-12-17 on the sing-gpus-1 rig, 7×RTX 3090)
- **Scope**: Basalt-Ampere v0.7.2-ampere.1 (sm_86 fork of Basalt-Ada), Qwen4-35B-A3B GSQ-RCO IQ3_XXS
- **Status**: applied on the rig; replaces NInfer UD-IQ4_XS in the catalogue
- **Source**: https://github.com/dunkman/Basalt-Ampere (release v0.7.2-ampere.1) and issue #5; own measurements

## Claim

Upstream Basalt ships only Blackwell (sm_120) and Basalt-Ada is sm_89, but `dunkman/Basalt-Ampere`
exists (a fork of Basalt-Ada v0.7.2-ada.6) with an sm_86 binary. A pack converted from GGUF with
`--compat-bf16` (`hc8` section, no `hc_fp8`) works on a 3090. On an RTX 3090 (24 GB) with the
GSQ-RCO IQ3_XXS pack: **decode 208-234 tok/s, prefill 2.4-3.1k tok/s, VRAM 18.9 GiB, engine ctx
262,144 / published 245,760**.

## Method (recipe on the .50 rig)

    # 1) engine (release tarball, ~68 MB; no need to compile)
    tar xzf basalt-v0.7.2-ampere.1-linux-x64.tar.gz -C ~/llm-tests/basalt-ampere --strip-components=1
    python3 -m venv ~/llm-tests/basalt-ampere/.venv && .venv/bin/pip install -r requirements.txt
    # 2) GGUF (HF ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF): shard1 14.8 GB + ngram/Qwen4-35B-A3B-ngram-Q8_0.gguf 20.8 GB
    #    HF sha256: shard1 6c9edd5e…, ngram 537fac73… ; mmproj-Qwen4-35B-A3B-BF16.gguf 0.84 GB
    ln -s ngram/Qwen4-35B-A3B-ngram-Q8_0.gguf ...-00002-of-00002.gguf
    # 3) conversion (CPU, ~70 s) — hc8 with --compat-bf16, without --mtp-source
    .venv/bin/python tools/convert/convert.py --gguf <shard1> --mmproj <mmproj> --compat-bf16 \
        --name "Qwen4-35B-A3B GSQ-RCO IQ3_XXS" --out <pack.basalt> --force
    # 4) DFlash2 drafter (RadixArk/Qwen4-35B-A3B-Dflash2, 790 MB) — mtp_fetch.py's MTP is NOT Qwen4's
    .venv/bin/python tools/convert/convert.py --drafter <dir-Dflash2> --into <pack.basalt> --undo-dir <undo>
    # 5) wrapper: if the artifact ends in .basalt -> bin/basalt serve <pack> --python .venv/bin/python --host 0.0.0.0 --port $PORT --alias <id> ...
    # 6) served flags: --max-context 262144 --kv int8 --spec 8 --vision dynamic --resident-experts
    #    --fit-max-tokens --answer-room auto --reasoning-budget-tokens 8192 --max-running 1 --ple-io ram

## Evidence

- `--ple-io ram` is **essential**: with `direct` (n-gram table from SSD) prefill 2.3k, decode 71 tok/s;
  with `ram` (20.3 GiB table in RAM) prefill 3.1k, decode 208-234 tok/s (draft acc 100% on the 1..60 list, 48-63% on prose).
- Load: 34.2 GiB in 99 s (cuda0 13.0 GiB, ram 0.9 GiB, n-gram 20.3 GiB); kv 0.1/3.0 GiB cuda0 elastic.
- GPU0 VRAM 18.9/24.5 GiB. Host RAM 62/251 GiB used.
- Before (NInfer IQ4_XS): ctx 263,168, decode ~227-267 tok/s. After: same published ctx (245,760), decode 208-234.

## Implication and traps

- Official NVFP4/MXFP8 packs carry `hc_fp8` and `fp8_a8_gemm` → they fail on sm_86 (`requires sm_89 or higher`).
  The GGUF converted with `--compat-bf16` emits `hc8` (int8) and works.
- `tools/convert/mtp_fetch.py` downloads from `Qwen/Qwen3.8-Flash-Next` (dims 320×10240), not from Qwen4 (256×8192):
  the engine fails with `mtp: no 8-bit copy of attn_hyper_connection.input_mix_weight_down.weight`.
- Downloading shards with two `curl` at once corrupts the file (same size, different sha); always verify
  sha256 against HF. `pkill -f "curl.*huggingface"` over SSH kills your own session; use `pkill -x curl`.
- The local→rig VPN gives ~11 MB/s: download/convert on the rig (HF direct ~75 MB/s) instead of copying 40 GB packs.

## Related

- FIND-015 (1M ctx on Ada with nvfp4 + kv-resident), FIND-014 (nvfp4 batching), FIND-009 (GSQ-RCO IQ3_XXS).
- Strata (`alesha-pro/Strata`, sm_86 with 256K int8 KV and native GSQ-RCO) remains an untested alternative.
