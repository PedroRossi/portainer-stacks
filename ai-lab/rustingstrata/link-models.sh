#!/usr/bin/env bash
# The models RustingStrata offers by name, the way the llama.cpp router's presets named them (llama-server/models.ini).
#
# RustingStrata names a model after its file (without .gguf) and takes the mmproj*.gguf next to it as its vision
# projector. So each name gets a folder, $MODELS/rustingstrata/<name>/, holding <name>.gguf, a relative link to the
# model file, and a link to the model's own projector. Relative links work both on the host and in the container,
# where $MODELS is /models. RustingStrata lists the folder on every request, so a new link needs no restart.
#
# The router's downloads (the Hugging Face cache, $MODELS/hf-cache) are listed as they are, by file name.
#
# Usage: link-models.sh [MODELS]    (default: $LLM_HOME/models)
set -euo pipefail
models="${1:-${LLM_HOME:-$HOME/llm}/models}"

link() {  # link NAME MODEL [PROJECTOR], paths relative to $models
    local name=$1 model=$2 projector=${3:-} dir="$models/rustingstrata/$1"
    [ -f "$models/$model" ] || { echo "missing: $models/$model" >&2; return 1; }
    mkdir -p "$dir"
    ln -sfn "../../$model" "$dir/$name.gguf"
    if [ -n "$projector" ]; then
        [ -f "$models/$projector" ] || { echo "missing: $models/$projector" >&2; return 1; }
        ln -sfn "../../$projector" "$dir/$(basename "$projector")"
    fi
    echo "$name -> $model${projector:+ (projector: $projector)}"
}

# Qwen3.6-35B-A3B, Unsloth UD-Q2_K_XL, BF16 projector (loaded at start)
link qwen3.6-35b-a3b qwen3.6-35b-a3b-mtp/Qwen3.6-35B-A3B-UD-Q2_K_XL.gguf qwen3.6-35b-a3b-mtp/mmproj-BF16.gguf
# Gemma 4 26B-A4B, Google's QAT 4-bit (Unsloth UD-Q4_K_XL), BF16 projector
link gemma-4-26b-a4b gemma-4-26b-a4b-it-qat/gemma-4-26B-A4B-it-qat-UD-Q4_K_XL.gguf gemma-4-26b-a4b-it-qat/mmproj-BF16.gguf
# Qwen3.6-35B-A3B uncensored (HauhauCS Aggressive, Q2_K_P) with Unsloth's MTP block grafted in
# (morikomorizz/Qwen3.6-35B-A3B-Uncensored-HauhauCS-MTP). Its projector is byte-identical to HauhauCS's f16 one, which
# the router downloaded.
link qwen3.6-35b-a3b-uncensored-mtp qwen3.6-uncensored-mtp/Qwen3.6-35B-A3B-Uncensored-HauhauCS-MTP-Q2_K_P.gguf \
    hf-cache/models--HauhauCS--Qwen3.6-35B-A3B-Uncensored-HauhauCS-Aggressive/snapshots/f12a584fecbeb5f20001130d8ecd66c9327ae685/mmproj-Qwen3.6-35B-A3B-Uncensored-HauhauCS-Aggressive-f16.gguf
