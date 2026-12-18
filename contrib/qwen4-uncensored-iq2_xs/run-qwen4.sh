#!/bin/sh
# Fast quality-preserving invocation for AtomicChat/Qwen4-35B-A3B-Uncensored-AD-IQ2_XS
# on CPU-first laptops (tested: i5-8300H, 16 GB RAM, GTX 1050 Ti 4 GB).
#
# Setup once:
#   python3 c/coli import <model-shard-00001-of-00002.gguf> --out ~/colibri-models/qwen4-uncensored.colibri
#   (model lives in Atomic Chat: ~/.local/share/Atomic Chat/data/llamacpp/models/AtomicChat/Qwen4-35B-A3B-Uncensored-AD-IQ2_XS/)
#
# Environment overrides:
#   QWEN4_COLIBRI_MODEL  imported .colibri model dir
#   QWEN4_COLIBRI_BIN    path to the `coli` launcher (default: ~/Projects/colibri-rel/coli)
#   QWEN4_RAM            GB of host RAM allowed for resident experts (default: 13)
#   QWEN4_POLICY         quality (default) | balanced | experimental-fast
#   QWEN4_FAST=1         enable lossy fast router (experimental-fast --topk 4 --topp 0.7)
#   QWEN4_GPU            none (default) | auto | vulkan (CPU is faster than 4 GB Vulkan here)

COLI="${QWEN4_COLIBRI_BIN:-$HOME/Projects/colibri-rel/coli}"
MODEL="${QWEN4_COLIBRI_MODEL:-$HOME/colibri-models/qwen4-uncensored.colibri}"
RAM="${QWEN4_RAM:-13}"
GPU="${QWEN4_GPU:-none}"

if [ ! -f "$COLI" ] && [ -f "$(dirname "$0")/../../c/coli" ]; then
  COLI="$(cd "$(dirname "$0")/../.." && pwd)/c/coli"
fi

if [ "${QWEN4_FAST:-0}" = "1" ]; then
  exec python3 "$COLI" run --model "$MODEL" --gpu "$GPU" --auto-tier --ram "$RAM" \
    --policy experimental-fast --topk 4 --topp 0.7 "$@"
fi

exec python3 "$COLI" run --model "$MODEL" --gpu "$GPU" --auto-tier --ram "$RAM" \
  --policy "${QWEN4_POLICY:-quality}" "$@"
