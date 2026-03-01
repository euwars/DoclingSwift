# DoclingSwift

A Swift 6.2 wrapper around the [Docling](https://github.com/docling-project/docling) CLI for document conversion. Convert PDFs, DOCX, PPTX, HTML, images, audio, and 10+ other formats into Markdown, JSON, YAML, HTML, or plain text — all from Swift with full async/await and strict concurrency support.

## Prerequisites

DoclingSwift calls the `docling` CLI under the hood. Install it first:

```bash
pip install docling

# or with a specific Python version
pip3 install docling

# verify it works
docling --version
```

## Installation

Add DoclingSwift to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/your-org/DoclingSwift.git", from: "1.0.0"),
],
targets: [
    .target(
        name: "YourApp",
        dependencies: ["DoclingSwift"]
    ),
]
```

**Requires:** Swift 6.2+, macOS 14+ or Linux

## Quick Start

```swift
import DoclingSwift

let client = DoclingClient()

// Convert a local PDF to Markdown
let result = try await client.convert(
    source: .filePath("/path/to/document.pdf"),
    options: ConversionOptions(outputFormats: [.md])
)
print(result.stdout)

// Convert a URL to JSON
let result2 = try await client.convert(
    source: .url("https://arxiv.org/pdf/2408.09869"),
    options: ConversionOptions(
        outputFormats: [.json],
        outputDirectory: "/tmp/docling-output"
    )
)
```

## Usage

### Basic Conversion

```swift
let client = DoclingClient()

// Single file
let result = try await client.convert(source: .filePath("report.pdf"))

// Multiple files at once
let result = try await client.convert(sources: [
    .filePath("report.pdf"),
    .filePath("presentation.pptx"),
    .url("https://example.com/paper.pdf"),
])
```

### Multiple Output Formats

```swift
let result = try await client.convert(
    source: .filePath("document.pdf"),
    options: ConversionOptions(
        outputFormats: [.md, .json, .html, .text],
        outputDirectory: "~/output"
    )
)
```

### OCR with Custom Engine

```swift
let result = try await client.convert(
    source: .filePath("scanned.pdf"),
    options: ConversionOptions(
        ocrEngine: .easyocr,           // or .tesseract, .ocrmac, .rapidocr
        pageSegmentationMode: .singleBlock,
        outputFormats: [.md]
    )
)
```

### VLM Pipeline (Vision-Language Models)

Use the VLM pipeline for advanced document understanding:

```swift
let result = try await client.convert(
    source: .filePath("complex-layout.pdf"),
    options: ConversionOptions(
        pipeline: .vlm,
        vlmModel: .smoldocling,        // lightweight, runs locally
        device: .mps,                  // use Apple Silicon GPU
        outputFormats: [.md, .doctags]
    )
)
```

You can also pass any HuggingFace model ID:

```swift
let result = try await client.convert(
    source: .filePath("document.pdf"),
    options: ConversionOptions(
        pipeline: .vlm,
        vlmModelCustom: "your-org/your-custom-vlm",
        outputFormats: [.md]
    )
)
```

### Audio Transcription (ASR Pipeline)

```swift
let result = try await client.convert(
    source: .filePath("meeting.mp3"),
    options: ConversionOptions(
        pipeline: .asr,
        asrModel: .whisperLargeV3Turbo,
        outputFormats: [.md]
    )
)
```

On Apple Silicon, use MLX-optimized Whisper models:

```swift
let result = try await client.convert(
    source: .filePath("podcast.mp3"),
    options: ConversionOptions(
        pipeline: .asr,
        asrModel: .whisperLargeV3Mlx,  // MLX-accelerated
        device: .mps,
        outputFormats: [.text, .vtt]
    )
)
```

### Enrichment Options

Enable content enrichment for code, formulas, charts, and images:

```swift
let result = try await client.convert(
    source: .filePath("research-paper.pdf"),
    options: ConversionOptions(
        outputFormats: [.json],
        enrichment: EnrichmentOptions(
            doCodeEnrichment: true,
            doFormulaEnrichment: true,
            doPictureClassification: true,
            doPictureDescription: true,
            doChartExtraction: true
        )
    )
)
```

### Streaming Output

Get real-time stdout/stderr as the conversion runs:

```swift
let (stream, waitForExit) = try client.convertStreaming(
    source: .filePath("large-document.pdf"),
    options: ConversionOptions(outputFormats: [.md], verbose: 2)
)

for await line in stream {
    switch line {
    case .stdout(let text): print("OUT: \(text)", terminator: "")
    case .stderr(let text): print("LOG: \(text)", terminator: "")
    }
}

let exitCode = await waitForExit()
print("Finished with exit code: \(exitCode)")
```

### Verify Installation

```swift
let client = DoclingClient()
let version = try await client.verifyInstallation()
print("Docling version: \(version)")
```

### Custom Executable Path

If `docling` isn't on your PATH, point to it directly:

```swift
let client = DoclingClient(
    doclingPath: "/Users/me/.venv/bin/docling"
)
```

## Environment Variables & `.env` File

Docling respects several environment variables for model downloads, performance tuning, and caching. DoclingSwift lets you pass these in three ways.

### Option 1: `.env` File

Create a `.env` file in your project:

```env
# .env
HF_TOKEN=hf_your_huggingface_token_here
OMP_NUM_THREADS=8
DOCLING_ARTIFACTS_PATH=/Users/me/.cache/docling-models
```

Then load it:

```swift
let client = try DoclingClient(envFilePath: ".env")

// or with a custom docling path
let client = try DoclingClient(
    doclingPath: "/opt/venv/bin/docling",
    envFilePath: "/path/to/.env"
)
```

### Option 2: Inline Environment Variables

```swift
let client = DoclingClient(environment: [
    "HF_TOKEN": "hf_your_token_here",
    "OMP_NUM_THREADS": "8",
    "DOCLING_ARTIFACTS_PATH": "/path/to/models",
])
```

### Option 3: System Environment

If the variables are already set in your shell (e.g. via `export`), DoclingSwift passes them through automatically — no extra configuration needed.

### Supported Environment Variables

| Variable | Purpose |
|---|---|
| `HF_TOKEN` | HuggingFace token for downloading gated models (VLM, ASR) |
| `HF_HOME` | Custom HuggingFace cache directory |
| `DOCLING_ARTIFACTS_PATH` | Path to pre-downloaded docling model artifacts |
| `OMP_NUM_THREADS` | Number of CPU threads (default: 4) |
| `TORCH_HOME` | PyTorch model cache directory |
| `EASYOCR_MODULE_PATH` | Custom path for EasyOCR models |
| `SSL_CERT_FILE` | Custom SSL certificate for network requests |
| `REQUESTS_CA_BUNDLE` | CA bundle for Python requests library |

## Can I Use OpenAI or External LLM APIs?

**Short answer:** Not directly through the docling CLI (yet).

Docling's VLM pipeline runs models **locally** using HuggingFace Transformers. It does not call OpenAI, Anthropic, or other hosted APIs. All the VLM models listed below run on your machine:

| Model | Size | Notes |
|---|---|---|
| `SmolDocling-256M` | 256M params | Lightweight, fast, good default |
| `Granite Vision 1.0` | ~1B params | IBM's document model |
| `Deepseek VL2 OCR` | ~1B params | Strong OCR capabilities |
| `Phi-4 Multimodal` | ~4B params | Microsoft's multimodal model |
| `Qwen2.5-VL 3B/7B/72B` | 3-72B | Alibaba's vision-language family |
| `Pixtral 12B` | 12B params | Mistral's vision model |
| `Granite 3.2 Vision 2B` | 2B params | IBM's latest vision model |

**What if you want to use an external API?** You have a few options:

1. **Use docling for extraction, then send to an LLM.** Convert your document to Markdown/JSON with docling, then pass the text to OpenAI, Claude, or any LLM API for further processing (summarization, Q&A, etc.). This is the most common pattern.

2. **Custom VLM model.** If you have a model hosted on HuggingFace (even a fine-tuned one), pass it via `vlmModelCustom`:
   ```swift
   options: ConversionOptions(
       pipeline: .vlm,
       vlmModelCustom: "your-org/your-model"
   )
   ```

3. **docling-serve.** The [docling-serve](https://github.com/docling-project/docling-serve) project exposes docling as an HTTP API and has experimental support for external VLM endpoints. This is separate from the CLI.

## Full Options Reference

### Input Formats (17)

`pdf`, `docx`, `pptx`, `html`, `image`, `asciidoc`, `md`, `csv`, `xlsx`, `xml_uspto`, `xml_jats`, `xml_xbrl`, `mets_gbs`, `json_docling`, `audio`, `vtt`, `latex`

### Output Formats (8)

`md`, `json`, `yaml`, `html`, `html_split_page`, `text`, `doctags`, `vtt`

### Pipelines

| Pipeline | Use Case |
|---|---|
| `standard` | Default. Rule-based layout analysis + OCR |
| `vlm` | Vision-Language Model for complex layouts |
| `asr` | Automatic Speech Recognition for audio |
| `legacy` | Older pipeline, backward compatibility |

### Devices

| Device | When to Use |
|---|---|
| `auto` | Let docling pick the best device |
| `cpu` | Force CPU (always works) |
| `mps` | Apple Silicon GPU (M1/M2/M3/M4) |
| `cuda` | NVIDIA GPU |
| `xpu` | Intel GPU |

### Error Handling

```swift
do {
    let result = try await client.convert(source: .filePath("doc.pdf"))
} catch DoclingError.executableNotFound(let path) {
    print("docling not found at: \(path)")
    print("Run: pip install docling")
} catch DoclingError.conversionFailed(let exitCode, let stderr) {
    print("Conversion failed (\(exitCode)): \(stderr)")
} catch DoclingError.invalidSource(let description) {
    print("Bad input: \(description)")
}
```

## Linux Support

DoclingSwift works on Linux with no code changes. All Foundation APIs it uses (`Process`, `Pipe`, `FileHandle`, `FileManager`, `ProcessInfo`) are available in swift-corelibs-foundation.

### Setup on Linux

```bash
# 1. Install Swift 6.2+
# See https://swift.org/install for your distro

# 2. Install docling
pip3 install docling

# 3. Build & test
swift build
swift test
```

### Linux-Specific Notes

| Topic | Details |
|---|---|
| **Device** | Use `.cuda` for NVIDIA GPUs, `.cpu` as fallback. `.mps` is macOS-only (Apple Silicon). |
| **OCR** | `.ocrmac` is macOS-only. Use `.easyocr`, `.tesseract`, or `.rapidocr` on Linux. |
| **ASR Models** | MLX Whisper variants (e.g. `.whisperLargeV3Mlx`) require Apple Silicon. Use the standard OpenAI Whisper variants on Linux. |
| **Executable path** | If using a virtualenv, pass the full path: `DoclingClient(doclingPath: "/opt/venv/bin/docling")` |
| **GPU support** | For CUDA, install docling with GPU extras: `pip install docling[gpu]` and set `device: .cuda` |

### Example: Linux with CUDA

```swift
let client = DoclingClient(
    doclingPath: "/opt/venv/bin/docling",
    environment: [
        "HF_TOKEN": "hf_your_token",
        "OMP_NUM_THREADS": "16",
    ]
)

let result = try await client.convert(
    source: .filePath("/data/documents/report.pdf"),
    options: ConversionOptions(
        pipeline: .vlm,
        vlmModel: .smoldocling,
        device: .cuda,
        outputFormats: [.md, .json],
        outputDirectory: "/data/output"
    )
)
```

### Example: Linux Server (CPU-only, headless)

```swift
let client = try DoclingClient(
    doclingPath: "/opt/venv/bin/docling",
    envFilePath: "/etc/docling/.env"
)

let result = try await client.convert(
    source: .url("https://example.com/document.pdf"),
    options: ConversionOptions(
        ocrEngine: .tesseract,
        device: .cpu,
        outputFormats: [.json],
        outputDirectory: "/tmp/output"
    )
)
```

## Project Structure

```
Sources/DoclingSwift/
  DoclingClient.swift        — Public API: convert, convertStreaming, verifyInstallation
  ConversionOptions.swift    — All enums + options struct + argument builder
  ConversionResult.swift     — Result struct (stdout, stderr, exitCode, outputDirectory)
  DoclingError.swift         — Typed error enum
  ProcessRunner.swift        — Internal async Process execution

Tests/DoclingSwiftTests/
  CommandBuilderTests.swift      — Argument assembly tests
  ConversionOptionsTests.swift   — Enum and default value tests
  DoclingClientTests.swift       — Client construction and error tests
```

## Running Tests

```bash
swift test
```

All 40 unit tests run without needing docling installed — they test argument building, option defaults, and error paths only.

## License

MIT
