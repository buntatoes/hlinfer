# hlinfer

[![License: BSD-3-Clause](https://img.shields.io/badge/License-BSD_3--Clause-green.svg)](LICENSE)

Standalone local LLM runner and Hugging Face inference CLI written in **H** (`src/hlinfer.hln`), built on [`hltensor`](https://github.com/hlangdev/hllibs/tree/main/hltensor).

`hlinfer` downloads `.safetensors` models from Hugging Face, quantizes weights (`Q4_K`, `Q8_K`, `Q4_0`, `Q8_0`, or `FP32`) for CPU execution, and streams text generation in an interactive terminal session or one-shot CLI without Python, PyTorch, CUDA, or C++.

> [!WARNING]
> Targets Linux `x86_64` only. Built and tested on Linux `x86_64`; behavior on other hardware or operating systems is untested.

> [!NOTE]
> AI was used throughout development of this project.

## Installation

Requires the [H toolchain](https://github.com/hlangdev/h-lang) (`hlc` and `hlpkg`).

### Install Script

```sh
curl -fsSL https://raw.githubusercontent.com/hlangdev/hlinfer/main/scripts/install.sh | sh
```

Set `PREFIX=/usr/local` to install into a custom prefix.

### `hlpkg`

```sh
hlpkg install hlangdev/hlinfer --name hlinfer
```

### Build from Source

```sh
git clone https://github.com/hlangdev/hlinfer.git
cd hlinfer
make build
make test
make install
```

`make install` installs the binary to `~/.local/bin/hlinfer` and the manual page to `~/.local/share/man/man1/hlinfer.1` (`man 1 hlinfer`).

### Use as an H Library

Add `hlinfer` to `h.toml`:

```toml
[dependencies]
hlinfer = { github = "hlangdev/hlinfer" }
```

Import it in H:

```hln
import "hlinfer" as infer
```

## Quick Start

Pull a model and start an interactive chat using a built-in alias or any Hugging Face `owner/repo`:

```sh
hlinfer qwen3:1.7b
```

Run a single prompt:

```sh
hlinfer run qwen2.5-coder:1.5b "Write a binary search in C" --quant q4 -n 256
```

Adjust sampling, disable Qwen3 thinking output, or run against a local checkpoint directory:

```sh
hlinfer chat ./my-model --no-think --temp 0.2 --ctx 4096
```

Manage cached models and run the built-in GQA microbenchmark:

```sh
hlinfer pull smollm2:360m
hlinfer list
hlinfer rm smollm2:360m
hlinfer bench -T 8
```

For private or gated Hugging Face repositories, set `HF_TOKEN` in the environment (authorization headers are stripped on cross-host CDN redirects). Set `HLINFER_HOME` to change the cache directory from `~/.cache/hlinfer`.

## Architecture

- **Single-file source (`src/hlinfer.hln`):** CLI, HTTPS Hugging Face downloader, `.hlmap` mmap weight cache, and transformer decode loop live in one file.
- **Arena-backed decode:** Single-threaded decode (`-T 1`) runs inside `@[nogc]` code using lexically scoped `with_arena` scratch buffers with no GC heap allocations per token.
- **Memory-mapped cache:** First load quantizes BF16/FP16 `.safetensors` weights into a 64-byte-aligned `model.<quant>.hlmap` file; subsequent runs map weights read-only via `mmap`.
- **Supported decoders:** LLaMA, Qwen2.5, Qwen3 (including per-head `q_norm` and `k_norm`), and SmolLM2 decoder architectures with GQA, RMSNorm, SwiGLU, split-half NeoX or interleaved RoPE, and optional QKV biases via `hltensor`.
- **CPU execution only:** Matrix kernels execute on CPU through `hltensor` (`Q4_K`, `Q8_K`, `Q4_0`, `Q8_0`, `FP32`); GPU backends are not included.

## Documentation and Contributing

- **[CHANGELOG.md](CHANGELOG.md) and [GitHub Releases](https://github.com/hlangdev/hlinfer/releases):** Release history.
- **[man/man1/hlinfer.1](man/man1/hlinfer.1):** Command-line reference.
- **[CONTRIBUTING.md](CONTRIBUTING.md):** Build, test, and pull request guidelines.

## License

BSD 3-Clause License (`Copyright (c) 2026 buntatoes`). See [LICENSE](LICENSE).
