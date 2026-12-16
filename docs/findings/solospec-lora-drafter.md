---
id: FIND-007
doc_kind: reference
date: 2026-12-15
confidence: high
scope: NVIDIA SoloSpec (NVlabs/SoloSpec, MIT); runtimes PyTorch/SGLang/vLLM; modelos con checkpoint publicado
read_when: "Al evaluar aceleración de decode por decodificación especulativa self-drafting (LoRA), o al comparar con MTP/DFlash2"
tags: [solospec, nvidia, speculation, lora, decode, vram]
language: es
---

# Finding: SoloSpec — el propio LLM hace de drafter con un LoRA, ~3x decode sin modelo externo

- **Author**: NVIDIA NVlabs (repo) + verificación 2026-12-15
- **Scope**: cualquier LLM con checkpoint SoloSpec publicado; medición oficial en GB200/GB300 y RTX PRO 6000
- **Estado**: referencia (no probeado en nuestra GPU)
- **Fuente**: https://github.com/NVlabs/SoloSpec · https://huggingface.co/collections/nvidia/solospec · paper nvlabs.github.io/SoloSpec

## Afirmación

SoloSpec convierte un LLM en su propio drafter difusivo: un adaptador LoRA propone varios tokens en paralelo y el mismo modelo congelado verifica cuáles conservar, manteniendo la distribución de salida y con overhead de VRAM bajo (LoRA ~33-400M parámetros).

## Método

Lectura del repo oficial (NVlabs/SoloSpec, MIT, 139 stars, checkpoints publicados el 12-12-2026) y de la ficha de HF de Qwen3.8-27B-SoloSpec; verificación de qué runtimes soporta y en qué GPUs está medido.

## Evidencia

- Mecanismo: dos pases (two-pass: draft y verify en secuencia) o uno (one-pass: verifica la propuesta actual mientras drafea la siguiente en el mismo forward pass). El LoRA modifica proyecciones de atención/Mamba; LiteTree ordena las continuaciones candidatas.
- Velocidad (ficha nvidia/Qwen3.8-27B-SoloSpec, batch 1, 71 prompts coding, GB200): baseline SGLang AR 168.29 tok/s decode → **3.22x y 3.21x** decode, **2.59x** end-to-end.
- Ojo con el 3x: en **GB300 no se mantiene** — el checkpoint released alcanza 2.45x, por debajo de DFlash2 (2.88x) en esa config (fuente i10x). El 3x es de GB200 con SGLang patch.
- VRAM: el LoRA es pequeño (369 MB en fp32; cuantizado, menos). Overhead bajo frente a drafter externo.
- Model zoo con checkpoints: Qwen3.8-27B (two-pass 92M / one-pass 402M), DiffusionGemma 26B-A4B (368M), Nemotron 3.5 Lightning 30B-A3B (293M). "Coming soon": Qwen3.6-35B-A3B, Qwen3.5-9B, Qwen3-8B, Gemma-4, Inkling-2-Mini.
- Runtimes: PyTorch, SGLang (Qwen3.8), vLLM (Nemotron). **No hay runtime llama.cpp/llamAmpere** → no aplica directo a nuestra GPU local ni a la 4090 con llamAmpere.

## Implicación

- Señal válida de automejora del loop: la decodificación especulativa self-drafting por LoRA es una línea real y NVIDIA ya la publica. Para nuestra 4090 (llamAmpere/llama.cpp) **no es accionable hoy** porque no hay runtime; sería señal a vigilar si aparece port o si el usuario monta SGLang/vLLM en la 4090.
- Comparación honesta: 3x en GB200 ≠ 3x en consumer. En GB300 queda por detrás de DFlash2. En our case ya usamos MTP/DFlash2 (llamAmpere draft-mtp-adaptive), que es la equivalente con drafter embebido.
- El punto forte de SoloSpec es el overhead de VRAM bajo (LoRA pequeño) y no necesitar un segundo modelo; el punto débil es que depende de runtimes (SGLang/vLLM) que no son los nuestros.

## Related

- FIND-004 (baseline-v2-plestream): usamos draft-mtp-adaptive (MTP/DFlash2), la ruta con drafter embebido en llamAmpere.
- FIND-005 (truetok): harness para comparar engines con receipts sellados si aparece un port.