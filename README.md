# hlinfer

[![License: BSD-3-Clause](https://img.shields.io/badge/License-BSD_3--Clause-blue.svg)](LICENSE)

A standalone local LLM runner and Hugging Face inference engine written in a single readable **H** source file (`src/hlinfer.hln`), powered by [`hltensor`](https://github.com/buntatoes/hllibs/tree/main/hltensor).

Pull `.safetensors` models directly from Hugging Face, quantize weights to `Q4_K`, `Q8_K`, `Q4_0`, `Q8_0`, or `FP32` on CPU, and stream responses in a terminal UI or one-shot CLI without Python, PyTorch, CUDA, or C++.

> [!WARNING]
> Linux only (`x86_64`). This has only been built and tested on my Linux PC; results and compatibility on other hardware or systems may vary.

> [!NOTE]
> **Developer's Note:** AI was used throughout this project for coding/development.

## Install

Requires the [H toolchain](https://github.com/buntatoes/h-lang) (`hlc` and `hlpkg`).

### Option 1: Install script

```sh
curl -fsSL https://raw.githubusercontent.com/buntatoes/hlinfer/main/scripts/install.sh | sh
```

Install into a custom prefix with `PREFIX=/usr/local sh`.

### Option 2: `hlpkg` package manager

```sh
hlpkg install buntatoes/hlinfer --name hlinfer
```

### Option 3: Build from source

```sh
git clone https://github.com/buntatoes/hlinfer.git
cd hlinfer
make build
make test
make install
```

This installs `hlinfer` to `~/.local/bin/hlinfer` and the manual page to `~/.local/share/man/man1/hlinfer.1` (`man 1 hlinfer`).

### Use as an H library

Add `hlinfer` to your project's `h.toml`:

```toml
[dependencies]
hlinfer = { github = "buntatoes/hlinfer" }
```

Then import it directly from H:

```hln
import "hlinfer" as infer
```

## Quick Start

Pull and chat interactively with a built-in alias or any Hugging Face `owner/repo`:

```sh
hlinfer qwen3:1.7b
```

Run a single prompt:

```sh
hlinfer run qwen2.5-coder:1.5b "Write a binary search in C" --quant q4 -n 256
```

Disable Qwen3 thinking traces, adjust sampling, or run on a local checkpoint directory:

```sh
hlinfer chat ./my-model --no-think --temp 0.2 --ctx 4096
```

Manage cached weights and run the built-in GQA microbenchmark:

```sh
hlinfer pull smollm2:360m
hlinfer list
hlinfer rm smollm2:360m
hlinfer bench -T 8
```

Private or gated Hugging Face repositories read `HF_TOKEN` from the environment (credentials are stripped across cross-host CDN redirects). Set `HLINFER_HOME` to override `~/.cache/hlinfer`.

## Design

- **Single-file implementation (`src/hlinfer.hln`):** CLI, HTTPS Hugging Face downloader, `.hlmap` mmap cache, and transformer decode loop live in one file.
- **`@[nogc]` + `with_arena` decode:** Single-threaded inference (`-T 1`) allocates per-token scratch buffers inside a lexically scoped arena with no GC heap traffic.
- **Fast warm startup:** First load quantizes Hugging Face BF16/FP16 `.safetensors` weights into a 64-byte-aligned `model.<quant>.hlmap` cache file; subsequent loads map weight slices read-only with `mmap`.
- **Architecture support:** LLaMA, Qwen2.5, Qwen3 (including per-head `q_norm` and `k_norm`), and SmolLM2 decoder topologies using GQA, RMSNorm, SwiGLU, split-half NeoX or interleaved RoPE, and optional QKV biases via `hltensor`.
- **CPU execution:** Runs quantized matrix kernels on CPU via `hltensor` (`Q4_K`, `Q8_K`, `Q4_0`, `Q8_0`, `FP32`); GPU backends are not included.

## Contributing

Contributions, bug fixes, and test reports on different hardware and operating systems are welcome. Run `make build` and `make test` before opening a pull request, and keep changes scoped to the task without local paths or machine-specific details.

All contributions are subject to the [Contributor License Agreement (CLA)](CLA.md). By opening a pull request or submitting a patch, you agree to the terms in [CLA.md](CLA.md) (see [CONTRIBUTING.md](CONTRIBUTING.md) for details).

## License

BSD 3-Clause License (`Copyright (c) 2026 buntatoes`). See [LICENSE](LICENSE) and [CLA.md](CLA.md).
