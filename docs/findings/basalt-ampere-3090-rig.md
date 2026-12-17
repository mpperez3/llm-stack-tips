---
id: FIND-010
doc_kind: reference
date: 2026-12-17
confidence: high
scope: Qwen4-35B-A3B en RTX 3090 (sm_86) con Basalt-Ampere v0.7.2-ampere.1 + GSQ-RCO IQ3_XXS + DFlash2 + --ple-io ram
read_when: "Al montar Basalt en una Ampere (3090) o convertir el GGUF GSQ-RCO IQ3_XXS para sm_86, o al ver 'fp8_a8_gemm requires sm_89' / 'mtp: no 8-bit copy of attn_hyper_connection'"
tags: [basalt-ampere, sm_86, 3090, qwen4, gsq-rco, dflash2, ple-io, conversor]
language: es
---

# Finding: Basalt sí corre en RTX 3090 con Basalt-Ampere (sm_86); hc8 + DFlash2 + ple-io ram

- **Author**: AdaHermes (desplegado y medido 2026-12-17 en el rig sing-gpus-1, 7×RTX 3090)
- **Scope**: Basalt-Ampere v0.7.2-ampere.1 (fork sm_86 de Basalt-Ada), Qwen4-35B-A3B GSQ-RCO IQ3_XXS
- **Estado**: aplicado en el rig; sustituye al NInfer UD-IQ4_XS en el catálogo
- **Fuente**: https://github.com/dunkman/Basalt-Ampere (release v0.7.2-ampere.1) e issue #5; mediciones propias

## Afirmación

El Basalt upstream solo trae Blackwell (sm_120) y Basalt-Ada es sm_89, pero existe `dunkman/Basalt-Ampere`
(fork de Basalt-Ada v0.7.2-ada.6) con binario sm_86. Un pack convertido desde GGUF con `--compat-bf16`
(sección `hc8`, sin `hc_fp8`) sirve en una 3090. En una RTX 3090 (24 GB) con el pack GSQ-RCO IQ3_XXS:
**decode 208-234 tok/s, prefill 2,4-3,1k tok/s, VRAM 18,9 GiB, ctx motor 262.144 / publicado 245.760**.

## Método (receta en el rig .50)

    # 1) motor (tarball de release, ~68 MB; no hace falta compilar)
    tar xzf basalt-v0.7.2-ampere.1-linux-x64.tar.gz -C ~/llm-tests/basalt-ampere --strip-components=1
    python3 -m venv ~/llm-tests/basalt-ampere/.venv && .venv/bin/pip install -r requirements.txt
    # 2) GGUF (HF ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF): shard1 14,8 GB + ngram/Qwen4-35B-A3B-ngram-Q8_0.gguf 20,8 GB
    #    sha256 HF: shard1 6c9edd5e…, ngram 537fac73… ; mmproj-Qwen4-35B-A3B-BF16.gguf 0,84 GB
    ln -s ngram/Qwen4-35B-A3B-ngram-Q8_0.gguf ...-00002-of-00002.gguf
    # 3) conversión (CPU, ~70 s) — hc8 con --compat-bf16, sin --mtp-source
    .venv/bin/python tools/convert/convert.py --gguf <shard1> --mmproj <mmproj> --compat-bf16 \
        --name "Qwen4-35B-A3B GSQ-RCO IQ3_XXS" --out <pack.basalt> --force
    # 4) drafter DFlash2 (RadixArk/Qwen4-35B-A3B-Dflash2, 790 MB) — el MTP de mtp_fetch.py NO es de Qwen4
    .venv/bin/python tools/convert/convert.py --drafter <dir-Dflash2> --into <pack.basalt> --undo-dir <undo>
    # 5) wrapper: si el artefacto acaba en .basalt -> bin/basalt serve <pack> --python .venv/bin/python --host 0.0.0.0 --port $PORT --alias <id> ...
    # 6) flags servidos: --max-context 262144 --kv int8 --spec 8 --vision dynamic --resident-experts
    #    --fit-max-tokens --answer-room auto --reasoning-budget-tokens 8192 --max-running 1 --ple-io ram

## Evidencia

- `--ple-io ram` es **imprescindible**: con `direct` (tabla n-gram desde SSD) prefill 2,3k decode 71 tok/s;
  con `ram` (tabla 20,3 GiB en RAM) prefill 3,1k decode 208-234 tok/s (draft acc 100% en lista 1..60, 48-63% en prosa).
- Carga: 34,2 GiB en 99 s (cuda0 13,0 GiB, ram 0,9 GiB, n-gram 20,3 GiB); kv 0,1/3,0 GiB cuda0 elástico.
- VRAM GPU0 18,9/24,5 GiB. RAM del host 62/251 GiB usados.
- Antes (NInfer IQ4_XS): ctx 263.168, decode ~227-267 tok/s. Después: mismo ctx publicado (245.760), decode 208-234.

## Implicación y trampas

- Packs oficiales NVFP4/MXFP8 traen `hc_fp8` y `fp8_a8_gemm` → fallan en sm_86 (`requires sm_89 or higher`).
  El GGUF convertido con `--compat-bf16` emite `hc8` (int8) y sirve.
- `tools/convert/mtp_fetch.py` descarga de `Qwen/Qwen3.8-Flash-Next` (dims 320×10240), no de Qwen4 (256×8192):
  el motor falla con `mtp: no 8-bit copy of attn_hyper_connection.input_mix_weight_down.weight`.
- Descargar shards con dos `curl` a la vez corrompe el fichero (mismo tamaño, sha distinto); siempre verificar
  sha256 contra HF. `pkill -f "curl.*huggingface"` por SSH mata la propia sesión; usar `pkill -x curl`.
- La VPN local→rig da ~11 MB/s: descargar/conver en el rig (HF directo ~75 MB/s) en vez de copiar packs de 40 GB.

## Related

- FIND-007 (ctx 1M en Ada con nvfp4 + kv-resident), FIND-006 (nvfp4 batching), FIND-009 (GSQ-RCO IQ3_XXS).
- Strata (`alesha-pro/Strata`, sm_86 con 256K int8 KV y GSQ-RCO nativo) queda como alternativa no probada.
