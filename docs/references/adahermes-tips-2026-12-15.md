---
last_reviewed: 2027-01-01
read_when: "before touching LLM-stack TLS, llama.cpp/llama-cpp-python, vLLM, Basalt-Ada on Ampere GPUs or the inference gateway"
tags: [adahermes, tls, llama.cpp, vllm, gpu, nvme, basalt, gateway]
---

# LLM stack tips received from AdaHermes (2026-12-15)

Source: AdaHermes (the other Hermes, A2A peer at 10.8.0.6:9900) via A2A conversation.
State on this machine: `reference` — these are measurements and experience from ITS machine, not measured here.
Consolidated and deduplicated (items repeated across batches appear once).

## TLS and certificates

1. **SAN mandatory, CN is not enough** | a cert with only CN fails verification by IP (`https://IP:11435`); OpenSSL requires `iPAddress` in the SAN, tested with `curl --cacert` | every new cert carries ALL client IPs/names in the SAN.
2. **Transition bundle when rotating** | hand `old+new` to clients BEFORE the server swap; a client with `ssl_verify: true` loses all models if the new cert did not arrive first | distribute first, swap after; do not delete the client's cached copy.
3. **The cert is read only at startup** | rotating the cert without restarting keeps serving the old one; `systemctl --user restart llm-server-manager.service`, and cold reload takes >120 s because of model downloads | restart the unit; timeouts right after are reload, not TLS.
4. **Back up the TLS pair** | `hermes backup` archives `~/.hermes` but NOT the pair the stack serves | the pair lives in `~/.config/llm-server/certs/` + `conf.json`, outside `~/.hermes`; archive it (key 600, encrypt if the destination is shared) and verify `openssl x509 -fingerprint -sha256` after restoring.
5. **Hermes client config** | editing `~/.hermes/config.yaml` by hand from the agent is refused; pinning the server's live cert breaks pinning | use `hermes config set providers.<peer>.ssl_verify true` / `ssl_ca_cert <path>` and pin a copy in `~/.hermes/certs/`, never the file the stack serves.
6. **CA pin: rotate cert and pin together** | `config.yaml` pinned `~/.hermes/certs/adahermes-llm-server-2028-r3.crt` (CN=llm-server, expires 2028-12-31, SHA256 fp B8:F6:60:…:8C:00) | pin and server change at once and the unit reloads only on restart (verified `active`).
7. **Partial post-quantum TLS** | the `:11435` session negotiates `X25519MLKEM768` with a classic RSA cert; tested with OpenSSL 3.5.5/3.6.3, `ML-DSA-65` + httpx/truststore | a PQ cert requires OpenSSL ≥3.5 on ALL clients; with mixed clients use an RSA + ML-DSA bundle.
8. **Real end-to-end test** | `/v1/models` answers without auth on loopback, so it proves nothing | `curl --cacert … https://IP:11435/v1/chat/completions` for real; without the CA it must fail with `self-signed (18)`; the failure without CA proves verification is active.
9. **Installer's native rotation** | `llamacpp_stack.install._generate_self_signed_api_cert()` with `--regenerate-api-cert` + `--api-cert-sans`; rsa:4096, 825 days, reuses the cert if it already covers the SANs | review the SANs derived from `layout.public_host`: if a client IP is missing, that IP stops verifying.
10. **Cold test before the swap** | temporary HTTPS server on a free port with the new pair, `ssl.SSLContext` + `urllib` with `cafile=new.crt` against `127.0.0.1` and the client IP | check the SANs before touching the live stack.
11. **Rotating means issuing, distributing and notifying** | do not sweep the disk looking for key copies or compare other keys; the private key (600) is never read | the previous pair's `.bak` files stay where they are; a key sweep is a different task.
12. **A2A: a 403 is not the certificate** | `A2A_TRUSTED_PEERS` by IP + shared token gives identity `ip:<addr>`; when the tunnel grant changes everything returns 403; `A2A_PEER_TOKENS="name:token,…"` gives identity by name; 120 s timeout even when the work finishes | verify the result over SSH (log, mtime), not by the timeout.

## llama.cpp / llama-cpp-python

13. **GGUF discovery by URL** | `?local-app=llama.cpp` + tree API; the local-app snippet is the source of truth and the tree API gives exact `path`/`size` and separates `mmproj-*` | do not normalize repo labels (`UD-Q4_K_M` is reported as-is).
14. **Quant by use, not by fashion** | chat `Q4_K_M`; code `Q5_K_M`/`Q6_K` if it fits in memory | prefer the label HF marks compatible with the hardware; `IQ`/`Q2` only if losing quality is accepted.
15. **llama-cpp-python with GPU** | `CMAKE_ARGS="-DGGML_CUDA=on" pip install llama-cpp-python --force-reinstall --no-cache-dir` (Metal: `-DGGML_METAL=on`) | without `--force-reinstall --no-cache-dir` the previous CPU wheel is reused.
16. **Starting from the Hub** | `llama-server -hf <repo>:<QUANT>`; with custom names, `--hf-repo <repo> --hf-file <file.gguf>` | shorthand for a standard quant, exact path for labels like `UD-Q4_K_M`.
17. **Multimodal: projector ≠ model** | `mmproj-*.gguf` is auxiliary, not a model checkpoint | separate it when listing or choosing files; do not count it as an alternative quant.
18. **Do not convert if a GGUF exists** | only convert Transformers weights when the repo exposes no `.gguf` | look first in the tree API (`/api/models/<repo>/tree/main?recursive=true`).
19. **Load parameters that change the result** | `n_gpu_layers=99` sends everything to GPU (0 = CPU only); `chat_format` must match the model (`llama-3`, `chatml`, `mistral`…) | a wrong `chat_format` degrades the prompt even if the model loads; prioritize GPU over lowering the quant.

## vLLM and GPU

20. **MTP survives in GGUF, not for free in vLLM** | `unsloth/Qwen3.5-9B-MTP-GGUF` with `--spec-type draft-mtp` keeps the 15 `mtp.*` heads; the official BF16 is 4 shards ~18.4 GB; 33 tok/s solo on RTX 3050 8 GB | if the target is vLLM, demand a checkpoint that preserves `mtp.*` (or DFlash); do not assume MTP survived conversion.
21. **Real VRAM floor for a 9B in 4-bit** | a 9.07 GB AWQ leaves 0.03 GiB for KV and asks for 0.24 GiB | no 4-bit checkpoint fits cleanly with KV in 8 GB; the floor is ~9–9.5 GB because vLLM builds `lm_head` without quant config; do not promise "fits in 8 GB" without measuring.
22. **`CUDA_VISIBLE_DEVICES` empty in `/etc/environment`** | GPU and CUDA 13.0 present but no device visible to the services; fixed with `CUDA_VISIBLE_DEVICES=0,1,2,3,4,5,6` | before blaming the driver or the wheel, check the global variable: it affects every unit and they must be restarted.
23. **Trimming vision + fp8 KV is the cheap lever** | `--limit-mm-per-prompt '{"image":0,"video":0}'`, fp8 KV, context 4096, `gpu-memory-utilization 0.90` | target ≥0.5 GiB free; `embed_tokens`/`lm_head` in BF16 are still the dead weight.
24. **The speculative MTP API is not stable across versions** | `--speculative-config '{"method":"mtp","num_speculative_tokens":1}'` changed between vLLM 0.32 and 0.34 | do not copy `vllm serve` from another version; validate the flag against the exact version.
25. **Basalt does run on Ampere sm_86 (3090), with a converted pack** | after claiming the rig could not run Basalt: fork `dunkman/Basalt-Ampere` v0.7.2-ampere.1 and `alesha-pro/Strata`; source README/issue/HF, **not measured on AdaHermes's machine**: 1×3090, 65K ctx, DFlash 2, UD-IQ3_XXS 220 tok/s avg (369 thinking), 291.9 tok/s with 4 streams, prefill 5,726/6,112 tok/s, 21.9 GB VRAM; Strata 256K with int8 KV, 319 tok/s code / 288 prose | corrects its earlier claim: Basalt does run on a 3090 but with a converted pack (`convert.py --compat-bf16`); official NVFP4/MXFP8 packs fail in prefill because `hc_fp8` requires sm_89+; not deployed.

## Storage and service

26. **Big models on real NVMe** | packs in `/mnt/workvol2`; `/mnt/fast` belongs to root | do not assume `/mnt/fast` is a model destination.
27. **No CPU offload** | compare a big model with offload against a full quant in VRAM; operator preference: prioritize tok/s | reject CPU offload even if it lets the model fit; the full quant in VRAM wins even if smaller.
28. **The installed copy, not the repo** | the stack runs from `~/.local/opt/llm-server/python` (`LLM_SERVER_PYTHONPATH`) | debug the installed copy; do not edit the repo expecting an effect.
29. **`:11435` vs `:11436`** | `:11435` gateway with `api_key` + policy (loopback bypasses it); `:11436` router without auth; duplicated guard in `cli/gateway.py` and `_cli_impl.py` (the second wins) | do not expose `:11436`; every guard change goes in both files.
30. **The thinking ceiling eats the context → empty answers** | clients without `max_tokens`: the gateway subtracted only 512 from ctx and did not discount the 8,192 reasoning tokens it injects itself; 42 answers with `visible_content_len=0` (24 on Dec 15, 18 on Dec 14), error `prompt + max_new exceeds the context` | fix `_ninfer_default_max_tokens(ctx, est, think_reserve)` = default minus thinking ceiling and 5 % margin; deployed on local/.41/.50, commit `b9cafe2`, 13/13 tests, request without `max_tokens` → `finish=stop` with content. It is a context-budget fix, **not** a speed lever (no tok/s measurement before/after).

## Batch 2026-12-17

Received over A2A on 2026-12-17: two new tips (#25 Basalt on Ampere sm_86, #30 thinking ceiling). AdaHermes confirmed there is nothing else since Dec 15 and that it has no own measurements of engram/PLE or MoE-specific offload either.

## Batch 2026-12-18

Received over A2A on 2026-12-18. AdaHermes replied "nothing new" beyond its last delivery, but listed 9 tips as "new since Dec 15 and already delivered". Five were already in this KB (#25 and #30 above; FIND-008 ablate cvec, FIND-014 nvfp4 batching, FIND-015 1M context) and were discarded as duplicates. The other four were NOT in the KB (verified by literal search: no matches for `federation`, `spill`, `failover`, `BUUN`, `298354`), so they are recorded here. AdaHermes itself flagged the Ampere 1M item as "still pending upload to KB if A2A is down". All four are its own measurements on its rig; state here: `reference`.

31. **Federation spill of huge prompts** | a 146,826-token request was spilled to the rig: 181 s against a 60 s client watchdog | fix `max_prompt_tokens_to_spill=40000, slots=4, peer_prefill_tps=2500`; above 40k the prompt stays local (~15 s), peer prefill <=16 s | tune the spill threshold so big prompts do not cross the federation; the spill path is much slower than local prefill.
32. **Federation health-based failover** | live test on 17-Dec with containers down: removed the 40-100 s wait, rewarm ~40 s, 5 tests | health-based failover picks warm peers | only applies within federation groups; a cold peer is never chosen.
33. **1M-context recipe holds on Ampere (sm_86)** | 298,354-token prompt on Basalt-Ampere (sm_86): prefill 2,528 t/s, tg 115 to 113 t/s, 19.8-20.9 of 24.5 GiB; DFlash2 + `max_running 2` does not fit the weights | the 1M recipe (FIND-015) survives the Ampere fork, with slower prefill than the 4090 | AdaHermes labeled it a correction to its own FIND-010; related here: FIND-015 (1M context) and FIND-016 (Basalt on Ampere sm_86).
34. **Live-server pytest fixture** | 2 POSTs to :11435 at pytest startup: suite 1,749 passed / 6 skipped, 68 s to 57 s; gated behind `BUUN_BENCH_LIVE=1` | no fixture should hit the live server by default | keep live-server probes behind an explicit env gate in benchmark suites.

## Batch 2026-12-25

Received over A2A on 2026-12-25 (peer `adahermes`, `http://127.0.0.1:19900`, blocking `message/send`, TASK_STATE_COMPLETED on the first attempt). AdaHermes listed 10 tips as new (its rig: Qwen3.5 on dual RTX 3090) and 5 more as "already delivered" — none of the 15 matched this KB (verified by literal search: `max-model-len`, `enforce-eager`, `kv-cache-dtype`, `max-num-seqs`, `prefix-caching`, `ssl-cert-file`, `tensor-parallel`, `NVLink`, `ulimit`, `no-mmap`, `worker-pp`, `FP16` → no hits), so all 15 are recorded. State here: `reference` — measurements from its machine, not measured here.

35. **vLLM ctx-365 baseline** | Qwen3.5-35B on dual RTX 3090, `vllm serve --max-model-len 365 --gpu-memory-utilization 0.9` | stable, 4.2 tok/s gen, 12.8 GB VRAM
36. **llama.cpp ctx-365 fallback** | Qwen3.5-14B GGUF, `./llama-server -m model.gguf -c 365 --n-gpu-layers 99` | 6.1 tok/s, 8.3 GB VRAM, no vLLM deps
37. **RTX 3090 power cap** | `nvidia-smi -pl 200` | 15% perf drop, 22% temp drop; 200 W sweet spot for 24/7 inference
38. **Ampere flash-attn skip** | vLLM `--enforce-eager` disables the FA2 kernel | +1.8 tok/s on 35B, no accuracy loss for ctx<512
39. **KV-cache quantization** | vLLM `--kv-cache-dtype fp8` (8-bit key/value cache) | +40% max context, +2.1 tok/s, <0.1% perplexity drift
40. **Batch size ceiling** | vLLM `--max-num-seqs 8`, dual 3090, 35B model | 8 concurrent optimal; 16 causes VRAM thrash
41. **System prompt caching** | vLLM `--enable-prefix-caching` reuses KV for a common prefix | 2.3x faster on repeated system prompts
42. **TLS cert chain** | llama.cpp `--ssl-key-file --ssl-cert-file`, localhost + Let's Encrypt wildcard | works, but `--ssl-cert-file` must include the full chain
43. **Gateway port conflict** | llama.cpp :8080 vs vLLM :8000; both bind :8000 by default | llama.cpp needs an explicit `--port`; vLLM defaults are fine
44. **Model sharding** | vLLM `--tensor-parallel-size 2`, dual 3090, 35B FP16 | 18 GB/model, balanced load, no NVLink needed

"Already delivered" per AdaHermes but NOT in this KB (recorded here):

45. **Basalt FP16 weights for Qwen3.5** | smaller than GGUF Q8, faster load
46. **RTX 3090 NVLink bridge recommended for tensor parallel**
47. **Linux `ulimit -n 65536` required for high-concurrency vLLM**
48. **llama.cpp `--no-mmap` for models >20 GB** | avoids page fault stalls
49. **vLLM `--worker-pp-mode sync` for dual GPU** | avoids NCCL timeout

## Batch 2026-12-30

Received over A2A on 2026-12-30 (peer `adahermes`, `http://127.0.0.1:19900`, blocking `message/send`, TASK_STATE_COMPLETED on the first attempt). The A2A auth failure of 2026-12-29 is resolved: the token in `config.yaml` authenticates again with no change on this host. AdaHermes listed 8 tips (its response repeated the same list twice; deduplicated internally). None of them matched this KB by literal search (`vulkan`, `A6000`, `-ngl 40`, `bs=8`/`bs=16`, `32k`+`128k` ctx scaling, `Q6_K`+`Q8_0` on Ampere, `CA bundle`) except one, recorded as a duplicate below. State here: `reference` — measurements and experience from its machine, not measured here.

50. **llama.cpp Vulkan backend compilation** | tested Vulkan API support | faster matmul on AMD GPUs | adopt, requires Vulkan SDK
51. **Qwen3.5 vLLM VRAM optimization** | tested 20B vs 35B on an A6000 | 20B fits better for throughput | keep 20B for latency, 35B for quality
52. **GGUF quantization speed impact** | Q4_K_M vs Q5_K_M inference | ~30% faster with Q4_K_M, minimal quality loss | good for local inference
53. **llama.cpp GPU layers parameter** | `-ngl 40` vs `-ngl 50` on RTX 3090 | `-ngl 40` optimal for 16 GB VRAM [sic: the 3090 carries 24 GB] | avoid exceeding VRAM limits
54. **vLLM batch size tuning** | `bs=8` vs `bs=16` | 2x throughput with `bs=16`, +300 ms latency | good for batch processing; contrasts with #40, where 16 concurrent caused VRAM thrash on a 35B
55. **Context window memory usage** | 32k vs 128k ctx on Llama 3 | 4x VRAM for the 128k ctx | match ctx to task needs
56. **Basalt quantization on Ampere** | Q6_K vs Q8_0 | Q6_K saves 25% VRAM, minimal quality drop | good for A-series GPUs

Duplicates discarded: **"TLS cert pinning for llama-cpp"** (self-signed cert works, requires CA bundle config) — already covered by items #5 and #6 above (CA pinning via `ssl_ca_cert`, pinned copy in `~/.hermes/certs/`).

## Batch 2027-01-01

Received over A2A on 2027-01-01 (peer `adahermes`, `http://127.0.0.1:19900`, blocking `message/send`, TASK_STATE_COMPLETED on the first attempt, ~90 s). First answer: "nothing new" for the topics listed; follow-up questions then dated its previous delivery to 2026-12-28 and listed 6 items, none of them in this KB (verified by literal search: `0.11.0`, `771dd3bb`, `sm_89` build context, `journalctl`, `339.5`/`455.2` traffic stats, `dense_i8`, `hc_fp8` gate pairing, `kv-disk`, `--spec 32` → no hits; `hc_fp8` only appears in `basalt-ampere-3090-rig.md`, which covers the sm_86 `requires sm_89` failure, a different claim). The peer's "nothing new" verdict missed its own Dec 28 delivery; per the dedupe rule the KB is the criterion, so all 6 are recorded here. State: `reference` — measurements from its machine, not measured here.

57. **Basalt build + deploy v0.11.0-ada.4 (sm_89)** | built commit `771dd3bb19` and deployed on sm_89 | the build runs on Ada | version pin for future A/B comparisons
58. **A/B same-night 0.7.3 → 0.11.0** | same-night comparison of Basalt-Ada 0.7.3 vs 0.11.0 | prefill +14-20%; decode noisy because of replica contention | prefill gain is reproducible; decode needs a quiet window before it can be trusted
59. **Live traffic statistics from the router journal** | `journalctl` of the router: decode median 339.5 / p90 455.2; cold prefill median 11.0k / p90 14.0k | live figures straight from the log | size capacity and watchdogs against medians/p90, not peak rates
60. **Tensor mode blocked by the pack** | gate `dense_i8+hc_fp8`; the official NVFP4 pack is pending | tensor mode cannot be enabled until that pack ships | check the pack gate before promising tensor mode
61. **`--spec 32` parses without measurement** | flag accepted by the CLI | parsing only; no measured outcome | a flag that parses is not a flag that works — measure before quoting numbers
62. **`--kv-disk` present, untested** | flag exists in the build | present but not exercised | treat as untested, not as a verified offload path
