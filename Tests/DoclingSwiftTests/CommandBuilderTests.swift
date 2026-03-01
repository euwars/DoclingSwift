@testable import DoclingSwift
import Testing

@Suite("Command Builder Tests")
struct CommandBuilderTests {
  @Test("Default options produce empty arguments")
  func defaultOptionsEmpty() {
    let options = ConversionOptions()
    let args = options.buildArguments()
    #expect(args.isEmpty)
  }

  @Test("Single output format")
  func singleOutputFormat() {
    let options = ConversionOptions(outputFormats: [.md])
    let args = options.buildArguments()
    #expect(args == ["--to", "md"])
  }

  @Test("Multiple output formats")
  func multipleOutputFormats() {
    let options = ConversionOptions(outputFormats: [.md, .json, .html])
    let args = options.buildArguments()
    #expect(args == ["--to", "md", "--to", "json", "--to", "html"])
  }

  @Test("Single input format")
  func singleInputFormat() {
    let options = ConversionOptions(inputFormats: [.pdf])
    let args = options.buildArguments()
    #expect(args == ["--from", "pdf"])
  }

  @Test("Multiple input formats")
  func multipleInputFormats() {
    let options = ConversionOptions(inputFormats: [.pdf, .docx])
    let args = options.buildArguments()
    #expect(args == ["--from", "pdf", "--from", "docx"])
  }

  @Test("Pipeline option")
  func pipelineOption() {
    let options = ConversionOptions(pipeline: .vlm)
    let args = options.buildArguments()
    #expect(args == ["--pipeline", "vlm"])
  }

  @Test("VLM model option")
  func vlmModelOption() {
    let options = ConversionOptions(vlmModel: .smoldocling)
    let args = options.buildArguments()
    #expect(args == ["--vlm-model", "ds4sd/SmolDocling-256M-preview"])
  }

  @Test("ASR model option")
  func asrModelOption() {
    let options = ConversionOptions(asrModel: .whisperTiny)
    let args = options.buildArguments()
    #expect(args == ["--asr-model", "openai/whisper-tiny"])
  }

  @Test("OCR engine option")
  func ocrEngineOption() {
    let options = ConversionOptions(ocrEngine: .tesseract)
    let args = options.buildArguments()
    #expect(args == ["--ocr-engine", "tesseract_cli"])
  }

  @Test("Page segmentation mode")
  func pageSegmentationMode() {
    let options = ConversionOptions(pageSegmentationMode: .singleBlock)
    let args = options.buildArguments()
    #expect(args == ["--psm", "6"])
  }

  @Test("Table mode option")
  func tableModeOption() {
    let options = ConversionOptions(tableMode: .accurate)
    let args = options.buildArguments()
    #expect(args == ["--table-mode", "accurate"])
  }

  @Test("PDF backend option")
  func pdfBackendOption() {
    let options = ConversionOptions(pdfBackend: .dlparseV4)
    let args = options.buildArguments()
    #expect(args == ["--pdf-backend", "dlparse_v4"])
  }

  @Test("Device option")
  func deviceOption() {
    let options = ConversionOptions(device: .mps)
    let args = options.buildArguments()
    #expect(args == ["--device", "mps"])
  }

  @Test("Image export mode option")
  func imageExportModeOption() {
    let options = ConversionOptions(imageExportMode: .embedded)
    let args = options.buildArguments()
    #expect(args == ["--image-export-mode", "embedded"])
  }

  @Test("Output directory option")
  func outputDirectoryOption() {
    let options = ConversionOptions(outputDirectory: "/tmp/output")
    let args = options.buildArguments()
    #expect(args == ["--output", "/tmp/output"])
  }

  @Test("Boolean enrichment flags - enabled")
  func enrichmentFlagsEnabled() {
    let enrichment = EnrichmentOptions(
      doCodeEnrichment: true,
      doFormulaEnrichment: true,
      doPictureClassification: true,
      doPictureDescription: true,
      doChartExtraction: true,
    )
    let options = ConversionOptions(enrichment: enrichment)
    let args = options.buildArguments()
    #expect(args.contains("--do-code-enrichment"))
    #expect(args.contains("--do-formula-enrichment"))
    #expect(args.contains("--do-picture-classification"))
    #expect(args.contains("--do-picture-description"))
    #expect(args.contains("--do-chart-extraction"))
  }

  @Test("Boolean enrichment flags - disabled")
  func enrichmentFlagsDisabled() {
    let enrichment = EnrichmentOptions(
      doCodeEnrichment: false,
      doFormulaEnrichment: false,
    )
    let options = ConversionOptions(enrichment: enrichment)
    let args = options.buildArguments()
    #expect(args.contains("--no-do-code-enrichment"))
    #expect(args.contains("--no-do-formula-enrichment"))
  }

  @Test("Abort on error flag")
  func abortOnErrorFlag() {
    let options = ConversionOptions(abortOnError: true)
    let args = options.buildArguments()
    #expect(args == ["--abort-on-error"])

    let options2 = ConversionOptions(abortOnError: false)
    let args2 = options2.buildArguments()
    #expect(args2 == ["--no-abort-on-error"])
  }

  @Test("Verbose flag")
  func verboseFlag() {
    let options = ConversionOptions(verbose: 3)
    let args = options.buildArguments()
    #expect(args == ["-v", "-v", "-v"])
  }

  @Test("Full complex configuration")
  func fullComplexConfiguration() {
    let options = ConversionOptions(
      inputFormats: [.pdf],
      outputFormats: [.md, .json],
      pipeline: .standard,
      ocrEngine: .easyocr,
      tableMode: .accurate,
      pdfBackend: .pypdfium2,
      device: .cpu,
      imageExportMode: .referenced,
      outputDirectory: "/tmp/out",
      enrichment: EnrichmentOptions(doCodeEnrichment: true),
      abortOnError: true,
      verbose: 1,
    )
    let args = options.buildArguments()

    #expect(args.contains("--from"))
    #expect(args.contains("pdf"))
    #expect(args.contains("--to"))
    #expect(args.contains("md"))
    #expect(args.contains("json"))
    #expect(args.contains("--pipeline"))
    #expect(args.contains("standard"))
    #expect(args.contains("--ocr-engine"))
    #expect(args.contains("easyocr"))
    #expect(args.contains("--table-mode"))
    #expect(args.contains("accurate"))
    #expect(args.contains("--pdf-backend"))
    #expect(args.contains("pypdfium2"))
    #expect(args.contains("--device"))
    #expect(args.contains("cpu"))
    #expect(args.contains("--image-export-mode"))
    #expect(args.contains("referenced"))
    #expect(args.contains("--output"))
    #expect(args.contains("/tmp/out"))
    #expect(args.contains("--do-code-enrichment"))
    #expect(args.contains("--abort-on-error"))
    #expect(args.contains("-v"))
  }
}
