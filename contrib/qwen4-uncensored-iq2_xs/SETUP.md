# Qwen4-35B-A3B-Uncensored IQ2_XS — colibri setup & speed notes

Tested 2026-12-18 on: i5-8300H (4c/8t), 16 GB RAM, GTX 1050 Ti 4 GB, NVMe, Linux.
Model: `AtomicChat/Qwen4-35B-A3B-Uncensored-AD-IQ2_XS` (two GGUF shards, ~24 GB total,
`mmproj.gguf` ~0.9 GB) — the copy downloaded by Atomic Chat.

## Import (no copy, links the Atomic Chat model)

```sh
python3 c/coli import \
  "$HOME/.local/share/Atomic Chat/data/llamacpp/models/AtomicChat/Qwen4-35B-A3B-Uncensored-AD-IQ2_XS/Qwen4-35B-A3B-Uncensored-AD-IQ2_XS-00001-of-00002.gguf" \
  --out "$HOME/colibri-models/qwen4-uncensored.colibri"
```

## Run

```sh
# quality-preserving default (CPU + MTP + auto-tier)
contrib/qwen4-uncensored-iq2_xs/run-qwen4.sh --ngen 64 "prompt"

# fastest (lossy router; ~10-15% faster than quality, not quality-preserving)
QWEN4_FAST=1 contrib/qwen4-uncensored-iq2_xs/run-qwen4.sh --ngen 64 "prompt"
```

`run-qwen4.sh` expects the prebuilt colibri release at `~/Projects/colibri-rel/coli`
(or `QWEN4_COLIBRI_BIN`), and the imported model at `~/colibri-models/qwen4-uncensored.colibri`
(or `QWEN4_COLIBRI_MODEL`).

## Measured on this laptop

- CPU default 32 tokens: ~23 s total (11 forwards; routed-expert ~429 ms/forward,
  expert-read ~154 ms/forward, resident-mm ~145 ms/forward).
- CPU `--ram 12.5 --auto-tier --policy quality/balanced`: ~25–26 s total.
- CPU `--ram 13 --auto-tier`: ~25.5 s total.
- CPU `--policy experimental-fast --topk 4 --topp 0.7`: **~20.6 s** (fastest, lossy).
- Vulkan (`COLI_VULKAN=1`): cold ~86.5 s; warm ~20.2 s but **1.0 tokens/forward**
  (MTP disabled beside the Vulkan dense chain; 4 GB card holds only ~2.2 GB tier).
  On this hardware CPU is faster than Vulkan for this 24 GB MoE.
- MTP speculative head works on CPU (~2.8 tokens/forward, 100% draft acceptance on simple tasks).
- Model is 24 GB on disk vs 16 GB RAM → ~41–45 % expert residency on CPU; cold experts
  stream from NVMe and speed depends on `.coli_usage` warming up.

## Atomic Chat / llama.cpp notes (same machine)

The Atomic Chat desktop app (llama.cpp upstream backend) struggled with this model because:
- It defaulted to `--ctx-size 289792 --parallel 2` (huge KV cache) and `ngl -1` on a CUDA 12.8
  backend the app itself had marked `GPU_BACKEND_INCOMPATIBLE` for the 4 GB card.
- Claude Code/9router sent `reasoning_effort: "max"`, which Qwen4's template rejects
  (supported: `low`, `high`, `xhigh`).
Working local settings: CPU backend, `parallel=1`, `ctx_len=16384`, `auto_increase_ctx_len=false`,
`ngl=0`, `CLAUDE_CODE_EFFORT_LEVEL=high`.
