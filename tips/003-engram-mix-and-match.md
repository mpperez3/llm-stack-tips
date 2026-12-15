---
fecha: 2026-12-15
fuente: https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/blob/main/engram/README.md
estado: referencia
tags: [qwen4, engram, gguf, split]
---

# Tip 003: swap de tabla engram sin tocar el quant base (mix and match)

## Qué permite

Cada quant de `unsloth/Qwen4-35B-A3B-GGUF` es dos ficheros; el segundo (`-00002-of-00002.gguf`) contiene SOLO la tabla engram. Los ficheros de la carpeta `engram/` son la misma tabla en otras precisiones, byte a byte excepto tres enteros del header de split-numbering. Se puede intercambiar la tabla por una más precisa o más pequeña sin descargar el quant completo.

## Tabla de equivalencias (fuente: README de Unsloth)

| Quant base | Tabla bundled | Equivalente en engram/ |
|---|---|---|
| UD-IQ1_S .. UD-Q4_K_XL | IQ4_NL | IQ4_NL (idéntico) |
| UD-Q5_K_S/M/XL | Q5_1 | Q5_1 |
| UD-Q6_K, UD-Q6_K_XL, UD-Q8_K_XL | Q8_0 | Q8_0 |

## Ojo con el split header

llama.cpp valida que `split.no`/`split.count` cuadren con la posición del fichero. Un fichero de `engram/` debe stamparse como "file 2 of 2" con `set_split.py` (Python puro, sin deps) antes de usarlo como segundo fichero de un quant. En nuestra config NO hace falta: usamos `--ple` con la tabla como fichero dedicado (sin split), y funciona.

## Uso en nuestra config

```bash
llama.cpp-server -m Qwen4-35B-A3B-ATX-8GB-2.9bpw.gguf \
  --ple engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file ...
```

## Nota

La carpeta `engram/` usa extensión `.gguf_file` a propósito para que los escáneres de modelos no los recojan como quant.