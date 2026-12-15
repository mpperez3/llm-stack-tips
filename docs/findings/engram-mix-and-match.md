---
id: FIND-003
doc_kind: reference
date: 2026-12-15
confidence: high
scope: quant GGUF de Qwen4-35B-A3B (unsloth) y carpeta engram/
read_when: "antes de intercambiar la tabla engram de un quant o de tocar el split header"
language: es
tags: [qwen4, engram, gguf, split]
---

# Finding: swap de tabla engram sin tocar el quant base (mix and match)

- **Author**: documentación de Unsloth, verificado
- **Scope**: quant GGUF de `unsloth/Qwen4-35B-A3B-GGUF`
- **Estado**: referencia
- **Fuente**: https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/blob/main/engram/README.md

## Afirmación

Se puede intercambiar la tabla engram por otra precisión sin descargar el quant completo: la tabla es el segundo fichero del quant y los ficheros de `engram/` son la misma tabla en otras precisiones.

## Método

Cada quant de `unsloth/Qwen4-35B-A3B-GGUF` es dos ficheros; el segundo (`-00002-of-00002.gguf`) contiene SOLO la tabla engram. Los ficheros de la carpeta `engram/` son la misma tabla en otras precisiones, byte a byte excepto tres enteros del header de split-numbering.

Tabla de equivalencias (fuente: README de Unsloth):

| Quant base | Tabla bundled | Equivalente en engram/ |
|---|---|---|
| UD-IQ1_S .. UD-Q4_K_XL | IQ4_NL | IQ4_NL (idéntico) |
| UD-Q5_K_S/M/XL | Q5_1 | Q5_1 |
| UD-Q6_K, UD-Q6_K_XL, UD-Q8_K_XL | Q8_0 | Q8_0 |

## Evidencia

- Ojo con el split header: llama.cpp valida que `split.no`/`split.count` cuadren con la posición del fichero. Un fichero de `engram/` debe stamparse como "file 2 of 2" con `set_split.py` (Python puro, sin deps) antes de usarlo como segundo fichero de un quant.
- En nuestra config NO hace falta: usamos `--ple` con la tabla como fichero dedicado (sin split), y funciona (ver `FIND-001`).
- La carpeta `engram/` usa extensión `.gguf_file` a propósito para que los escáneres de modelos no los recojan como quant.

Uso en nuestra config:

```bash
llama.cpp-server -m Qwen4-35B-A3B-ATX-8GB-2.9bpw.gguf \
  --ple engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file ...
```

## Implicación

Se puede subir o bajar la precisión de la tabla sin re-descargar el modelo; basta el fichero de `engram/` y, si se usa como segundo fichero de split, `set_split.py`.

## Related

- `FIND-001` (tabla Q8_0 en producción)
