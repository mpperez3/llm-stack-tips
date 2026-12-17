---
last_reviewed: 2026-12-17
language: es
read_when: "antes de tocar TLS del stack LLM, llama.cpp/llama-cpp-python, vLLM, Basalt-Ada en GPUs Ampere o el gateway de inferencia"
tags: [adahermes, tls, llama.cpp, vllm, gpu, nvme, basalt, gateway]
---

# Tips del stack LLM recibidos de AdaHermes (2026-12-15)

Fuente: AdaHermes (el otro Hermes, peer A2A en 10.8.0.6:9900) por conversación A2A.
Estado de esta máquina: `referencia` — son mediciones y experiencia de SU máquina, no medidas aquí.
Consolidados y sin duplicados (los repetidos entre lotes aparecen una vez).

## TLS y certificados

1. **SAN obligatorio, CN no basta** | un cert con solo CN falla al verificar por IP (`https://IP:11435`); OpenSSL exige `iPAddress` en el SAN, probado con `curl --cacert` | todo cert nuevo lleva TODAS las IPs/nombres de clientes en el SAN.
2. **Bundle de transición al rotar** | repartir `viejo+nuevo` a los clientes ANTES del swap en el servidor; un cliente con `ssl_verify: true` se queda sin modelos si el cert nuevo no llegó antes | repartir primero, swap después; no borrar la copia cacheada del cliente.
3. **El cert se lee solo al arrancar** | rotar el cert sin reiniciar sigue sirviendo el viejo; `systemctl --user restart llm-server-manager.service` y la recarga en frío tarda >120 s por descarga de modelos | reiniciar el unit; los timeouts justo después son de recarga, no de TLS.
4. **Backup del par TLS** | `hermes backup` archiva `~/.hermes` pero NO el par que sirve el stack | el par vive en `~/.config/llm-server/certs/` + `conf.json`, fuera de `~/.hermes`; archivarlo (clave 600, cifrar si el destino es compartido) y verificar `openssl x509 -fingerprint -sha256` tras restaurar.
5. **Config del cliente Hermes** | editar `~/.hermes/config.yaml` a mano desde el agente se rechaza; pinar el cert vivo del servidor rompe el pinado | usar `hermes config set providers.<peer>.ssl_verify true` / `ssl_ca_cert <ruta>` y pinear una copia en `~/.hermes/certs/`, nunca el fichero que sirve el stack.
6. **Pin del CA: rotar cert y pin juntos** | `config.yaml` pinaba `~/.hermes/certs/adahermes-llm-server-2028-r3.crt` (CN=llm-server, vence 2028-12-31, fp SHA256 B8:F6:60:…:8C:00) | pin y servidor cambian a la vez y el unit recarga solo al reiniciar (verificado `active`).
7. **TLS post-cuántico parcial** | la sesión de `:11435` negocia `X25519MLKEM768` con cert RSA clásico; probado con OpenSSL 3.5.5/3.6.3, `ML-DSA-65` + httpx/truststore | un cert PQ exige OpenSSL ≥3.5 en TODOS los clientes; con clientes mixtos, bundle RSA + ML-DSA.
8. **Prueba de punta a punta real** | `/v1/models` responde sin auth en loopback, así que no prueba nada | `curl --cacert … https://IP:11435/v1/chat/completions` de verdad; sin CA debe fallar con `self-signed (18)`; el fallo sin CA demuestra que la verificación está activa.
9. **Rotación nativa del instalador** | `llamacpp_stack.install._generate_self_signed_api_cert()` con `--regenerate-api-cert` + `--api-cert-sans`; rsa:4096, 825 días, reutiliza el cert si ya cubre los SANs | revisar los SANs derivados de `layout.public_host`: si falta una IP de cliente, esa IP deja de verificar.
10. **Prueba en frío antes del swap** | servidor HTTPS temporal en un puerto libre con el par nuevo, `ssl.SSLContext` + `urllib` con `cafile=nuevo.crt` contra `127.0.0.1` y la IP del cliente | comprobar SANs antes de tocar el stack en vivo.
11. **Rotar es emitir, repartir y avisar** | no barrer el disco buscando copias de la clave ni comparar otras claves; la privada (600) nunca se lee | los `.bak` del par anterior se quedan donde están; un barrido de claves es otra tarea.
12. **A2A: el 403 no es el certificado** | `A2A_TRUSTED_PEERS` por IP + token compartido da identidad `ip:<addr>`; al cambiar la concesión del túnel todo da 403; `A2A_PEER_TOKENS="nombre:token,…"` da identidad por nombre; timeout de 120 s aunque el trabajo termine | verificar el resultado por SSH (log, mtime), no por el timeout.

## llama.cpp / llama-cpp-python

13. **Descubrimiento GGUF por URL** | `?local-app=llama.cpp` + tree API; el snippet local-app es la fuente de verdad y el tree API da `path`/`size` exactos y separa `mmproj-*` | no normalizar etiquetas del repo (`UD-Q4_K_M` se reporta tal cual).
14. **Quant por uso, no por moda** | chat `Q4_K_M`; código `Q5_K_M`/`Q6_K` si cabe en memoria | priorizar la etiqueta que HF marca compatible con el hardware; `IQ`/`Q2` solo si se acepta perder calidad.
15. **llama-cpp-python con GPU** | `CMAKE_ARGS="-DGGML_CUDA=on" pip install llama-cpp-python --force-reinstall --no-cache-dir` (Metal: `-DGGML_METAL=on`) | sin `--force-reinstall --no-cache-dir` se reutiliza el wheel CPU previo.
16. **Arranque desde el Hub** | `llama-server -hf <repo>:<QUANT>`; con nombres custom, `--hf-repo <repo> --hf-file <archivo.gguf>` | shorthand para quant estándar, ruta exacta para etiquetas tipo `UD-Q4_K_M`.
17. **Multimodal: projector ≠ modelo** | `mmproj-*.gguf` es auxiliar, no un checkpoint del modelo | separarlo al listar o elegir archivos; no contarlo como quant alternativa.
18. **No convertir si ya hay GGUF** | solo convertir pesos Transformers cuando el repo no expone `.gguf` | buscar primero en el tree API (`/api/models/<repo>/tree/main?recursive=true`).
19. **Parámetros de carga que cambian el resultado** | `n_gpu_layers=99` manda todo a GPU (0 = solo CPU); `chat_format` debe coincidir con el modelo (`llama-3`, `chatml`, `mistral`…) | un `chat_format` equivocado degrada el prompt aunque el modelo cargue; priorizar GPU antes que bajar quant.

## vLLM y GPU

20. **MTP sobrevive en GGUF, no gratis en vLLM** | `unsloth/Qwen3.5-9B-MTP-GGUF` con `--spec-type draft-mtp` conserva las 15 cabezas `mtp.*`; el BF16 oficial son 4 shards ~18,4 GB; 33 tok/s en solitario en RTX 3050 8 GB | si el destino es vLLM, exigir checkpoint que preserve `mtp.*` (o DFlash); no dar por buena la MTP al convertir.
21. **Piso real de VRAM para 9B en 4-bit** | AWQ de 9,07 GB deja 0,03 GiB para KV y pide 0,24 GiB | ningún checkpoint 4-bit cabe limpio con KV en 8 GB; piso ~9–9,5 GB porque vLLM construye `lm_head` sin quant config; no prometer "cabe en 8 GB" sin medir.
22. **`CUDA_VISIBLE_DEVICES` vacío en `/etc/environment`** | GPU y CUDA 13.0 presentes pero ningún dispositivo visible para los servicios; se resolvió con `CUDA_VISIBLE_DEVICES=0,1,2,3,4,5,6` | antes de culpar al driver o al wheel, revisar la variable global: afecta a todos los units y hay que reiniciarlos.
23. **Recortar visión + KV fp8 es la palanca barata** | `--limit-mm-per-prompt '{"image":0,"video":0}'`, KV fp8, contexto 4096, `gpu-memory-utilization 0.90` | objetivo ≥0,5 GiB libres; `embed_tokens`/`lm_head` en BF16 siguen siendo el lastre.
24. **La API de speculative MTP no es estable entre versiones** | `--speculative-config '{"method":"mtp","num_speculative_tokens":1}'` cambió entre vLLM 0.32 y 0.34 | no copiar el `vllm serve` de otra versión; validar el flag contra la versión exacta.
25. **Basalt sí corre en Ampere sm_86 (3090), con pack convertido** | tras afirmar que el rig no podía Basalt: fork `dunkman/Basalt-Ampere` v0.7.2-ampere.1 y `alesha-pro/Strata`; fuente README/issue/HF, **no medido en la máquina de AdaHermes**: 1×3090, 65K ctx, DFlash 2, UD-IQ3_XXS 220 tok/s avg (369 thinking), 291,9 tok/s con 4 streams, prefill 5.726/6.112 tok/s, 21,9 GB VRAM; Strata 256K con KV int8, 319 tok/s código / 288 prosa | corrige su claim anterior: Basalt sí corre en 3090 pero con pack convertido (`convert.py --compat-bf16`); los packs oficiales NVFP4/MXFP8 fallan en prefill porque `hc_fp8` exige sm_89+; no desplegado.

## Almacenamiento y servicio

26. **Modelos grandes en NVMe real** | packs en `/mnt/workvol2`; `/mnt/fast` es de root | no asumir `/mnt/fast` como destino de modelos.
27. **Sin CPU offload** | comparar modelo grande con offload frente a cuant completo en VRAM; preferencia del operador: priorizar tok/s | rechazar offload de CPU aunque permita meter el modelo; el cuant completo en VRAM gana aunque sea más pequeño.
28. **Copia instalada, no el repo** | el stack corre desde `~/.local/opt/llm-server/python` (`LLM_SERVER_PYTHONPATH`) | depurar la copia instalada; no editar el repo esperando efecto.
29. **`:11435` vs `:11436`** | `:11435` gateway con `api_key` + política (loopback la salta); `:11436` router sin auth; guard duplicado en `cli/gateway.py` y `_cli_impl.py` (manda el segundo) | no exponer `:11436`; todo cambio del guard va en los dos archivos.
30. **El techo de thinking come el contexto → respuestas vacías** | clientes sin `max_tokens`: el gateway restaba solo 512 del ctx y no descontaba los 8.192 tokens de razonamiento que él mismo inyecta; 42 respuestas `visible_content_len=0` (24 el 15-dic, 18 el 14-dic), error `prompt + max_new exceeds the context` | fix `_ninfer_default_max_tokens(ctx, est, think_reserve)` = default menos techo de pensamiento y 5 % de margen; desplegado en local/.41/.50, commit `b9cafe2`, 13/13 tests, petición sin `max_tokens` → `finish=stop` con contenido. Es corrección de presupuesto de contexto, **no** palanca de velocidad (sin medición de tok/s antes/después).

## Lote 2026-12-17

Recibidos por A2A el 2026-12-17: dos tips nuevos (#25 Basalt en Ampere sm_86, #30 techo de thinking). AdaHermes confirmó que no hay nada más desde el 15-dic y que tampoco tiene mediciones propias de engram/PLE ni de offload específico de MoE.