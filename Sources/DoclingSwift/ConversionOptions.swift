// MARK: - Input Format

public enum InputFormat: String, Sendable, CaseIterable {
  case pdf
  case docx
  case pptx
  case html
  case image
  case asciidoc
  case md
  case csv
  case xlsx
  case xmlUsPto = "xml_uspto"
  case xmlJats = "xml_jats"
  case xmlXbrl = "xml_xbrl"
  case metsGbs = "mets_gbs"
  case jsonDocling = "json_docling"
  case audio
  case vtt
  case latex
}

// MARK: - Output Format

public enum OutputFormat: String, Sendable, CaseIterable {
  case md
  case json
  case yaml
  case html
  case htmlSplitPage = "html_split_page"
  case text
  case doctags
  case vtt
}

// MARK: - Pipeline

public enum Pipeline: String, Sendable, CaseIterable {
  case legacy
  case standard
  case vlm
  case asr
}

// MARK: - VLM Model

public enum VLMModel: String, Sendable, CaseIterable {
  case smoldocling = "ds4sd/SmolDocling-256M-preview"
  case graniteDocling = "ds4sd/docling-granite-vision-1.0-preview"
  case deepseekOcr = "ds4sd/deepseek-vl2-ocr"
  case phi4Multimodal = "microsoft/Phi-4-multimodal-instruct"
  case qwen25VL3BInstruct = "Qwen/Qwen2.5-VL-3B-Instruct"
  case qwen25VL7BInstruct = "Qwen/Qwen2.5-VL-7B-Instruct"
  case qwen25VL72BInstruct = "Qwen/Qwen2.5-VL-72B-Instruct"
  case qwenVL2BInstruct = "Qwen/Qwen2-VL-2B-Instruct"
  case qwenVL7BInstruct = "Qwen/Qwen2-VL-7B-Instruct"
  case pixtral12B = "mistralai/Pixtral-12B-2409"
  case granite32Vision2B = "ibm-granite/granite-3.2-vision-2b"
}

// MARK: - ASR Model

public enum ASRModel: String, Sendable, CaseIterable {
  case whisperTiny = "openai/whisper-tiny"
  case whisperSmall = "openai/whisper-small"
  case whisperMedium = "openai/whisper-medium"
  case whisperBase = "openai/whisper-base"
  case whisperLargeV3 = "openai/whisper-large-v3"
  case whisperLargeV3Turbo = "openai/whisper-large-v3-turbo"
  case whisperTinyMlx = "mlx-community/whisper-tiny-mlx"
  case whisperSmallMlx = "mlx-community/whisper-small-mlx"
  case whisperMediumMlx = "mlx-community/whisper-medium-mlx"
  case whisperBaseMlx = "mlx-community/whisper-base-mlx"
  case whisperLargeV3Mlx = "mlx-community/whisper-large-v3-mlx"
  case whisperLargeV3TurboMlx = "mlx-community/whisper-large-v3-turbo"
  case whisperTinyNative = "whisper_tiny"
  case whisperSmallNative = "whisper_small"
  case whisperMediumNative = "whisper_medium"
  case whisperBaseNative = "whisper_base"
  case whisperLargeV3Native = "whisper_large_v3"
  case whisperLargeV3TurboNative = "whisper_large_v3_turbo"
}

// MARK: - OCR Engine

public enum OCREngine: String, Sendable, CaseIterable {
  case auto
  case easyocr
  case ocrmac
  case rapidocr
  case tesserocr
  case tesseract = "tesseract_cli"
}

// MARK: - Page Segmentation Mode

public enum PageSegmentationMode: Int, Sendable, CaseIterable {
  case osdOnly = 0
  case autoOsd = 1
  case autoNoOsd = 2
  case fullyAutomatic = 3
  case singleColumn = 4
  case singleVerticalBlock = 5
  case singleBlock = 6
  case singleLine = 7
  case singleWord = 8
  case singleWordCircle = 9
  case singleChar = 10
  case sparseText = 11
  case sparseTextOsd = 12
  case rawLine = 13
}

// MARK: - Table Mode

public enum TableMode: String, Sendable, CaseIterable {
  case fast
  case accurate
}

// MARK: - PDF Backend

public enum PDFBackend: String, Sendable, CaseIterable {
  case pypdfium2
  case doclingParse = "docling_parse"
  case dlparseV1 = "dlparse_v1"
  case dlparseV2 = "dlparse_v2"
  case dlparseV4 = "dlparse_v4"
}

// MARK: - Device

public enum Device: String, Sendable, CaseIterable {
  case auto
  case cpu
  case cuda
  case mps
  case xpu
}

// MARK: - Image Export Mode

public enum ImageExportMode: String, Sendable, CaseIterable {
  case placeholder
  case embedded
  case referenced
}

// MARK: - Document Source

public enum DocumentSource: Sendable {
  case filePath(String)
  case url(String)

  public var argument: String {
    switch self {
    case let .filePath(path): path
    case let .url(url): url
    }
  }
}

// MARK: - Enrichment Options

public struct EnrichmentOptions: Sendable {
  public var doCodeEnrichment: Bool?
  public var doFormulaEnrichment: Bool?
  public var doPictureClassification: Bool?
  public var doPictureDescription: Bool?
  public var doChartExtraction: Bool?

  public init(
    doCodeEnrichment: Bool? = nil,
    doFormulaEnrichment: Bool? = nil,
    doPictureClassification: Bool? = nil,
    doPictureDescription: Bool? = nil,
    doChartExtraction: Bool? = nil,
  ) {
    self.doCodeEnrichment = doCodeEnrichment
    self.doFormulaEnrichment = doFormulaEnrichment
    self.doPictureClassification = doPictureClassification
    self.doPictureDescription = doPictureDescription
    self.doChartExtraction = doChartExtraction
  }
}

// MARK: - Conversion Options

public struct ConversionOptions: Sendable {
  public var inputFormats: [InputFormat]?
  public var outputFormats: [OutputFormat]?
  public var pipeline: Pipeline?
  public var vlmModel: VLMModel?
  public var vlmModelCustom: String?
  public var asrModel: ASRModel?
  public var asrModelCustom: String?
  public var ocrEngine: OCREngine?
  public var pageSegmentationMode: PageSegmentationMode?
  public var tableMode: TableMode?
  public var pdfBackend: PDFBackend?
  public var device: Device?
  public var imageExportMode: ImageExportMode?
  public var outputDirectory: String?
  public var enrichment: EnrichmentOptions?
  public var abortOnError: Bool?
  public var verbose: Int?

  public init(
    inputFormats: [InputFormat]? = nil,
    outputFormats: [OutputFormat]? = nil,
    pipeline: Pipeline? = nil,
    vlmModel: VLMModel? = nil,
    vlmModelCustom: String? = nil,
    asrModel: ASRModel? = nil,
    asrModelCustom: String? = nil,
    ocrEngine: OCREngine? = nil,
    pageSegmentationMode: PageSegmentationMode? = nil,
    tableMode: TableMode? = nil,
    pdfBackend: PDFBackend? = nil,
    device: Device? = nil,
    imageExportMode: ImageExportMode? = nil,
    outputDirectory: String? = nil,
    enrichment: EnrichmentOptions? = nil,
    abortOnError: Bool? = nil,
    verbose: Int? = nil,
  ) {
    self.inputFormats = inputFormats
    self.outputFormats = outputFormats
    self.pipeline = pipeline
    self.vlmModel = vlmModel
    self.vlmModelCustom = vlmModelCustom
    self.asrModel = asrModel
    self.asrModelCustom = asrModelCustom
    self.ocrEngine = ocrEngine
    self.pageSegmentationMode = pageSegmentationMode
    self.tableMode = tableMode
    self.pdfBackend = pdfBackend
    self.device = device
    self.imageExportMode = imageExportMode
    self.outputDirectory = outputDirectory
    self.enrichment = enrichment
    self.abortOnError = abortOnError
    self.verbose = verbose
  }

  package func buildArguments() -> [String] {
    var args: [String] = []

    if let inputFormats, !inputFormats.isEmpty {
      for format in inputFormats {
        args += ["--from", format.rawValue]
      }
    }

    if let outputFormats, !outputFormats.isEmpty {
      for format in outputFormats {
        args += ["--to", format.rawValue]
      }
    }

    if let pipeline {
      args += ["--pipeline", pipeline.rawValue]
    }

    if let vlmModel {
      args += ["--vlm-model", vlmModel.rawValue]
    }

    if let vlmModelCustom {
      args += ["--vlm-model", vlmModelCustom]
    }

    if let asrModel {
      args += ["--asr-model", asrModel.rawValue]
    }

    if let asrModelCustom {
      args += ["--asr-model", asrModelCustom]
    }

    if let ocrEngine {
      args += ["--ocr-engine", ocrEngine.rawValue]
    }

    if let pageSegmentationMode {
      args += ["--psm", String(pageSegmentationMode.rawValue)]
    }

    if let tableMode {
      args += ["--table-mode", tableMode.rawValue]
    }

    if let pdfBackend {
      args += ["--pdf-backend", pdfBackend.rawValue]
    }

    if let device {
      args += ["--device", device.rawValue]
    }

    if let imageExportMode {
      args += ["--image-export-mode", imageExportMode.rawValue]
    }

    if let outputDirectory {
      args += ["--output", outputDirectory]
    }

    if let enrichment {
      if let v = enrichment.doCodeEnrichment {
        args += [v ? "--do-code-enrichment" : "--no-do-code-enrichment"]
      }
      if let v = enrichment.doFormulaEnrichment {
        args += [v ? "--do-formula-enrichment" : "--no-do-formula-enrichment"]
      }
      if let v = enrichment.doPictureClassification {
        args += [v ? "--do-picture-classification" : "--no-do-picture-classification"]
      }
      if let v = enrichment.doPictureDescription {
        args += [v ? "--do-picture-description" : "--no-do-picture-description"]
      }
      if let v = enrichment.doChartExtraction {
        args += [v ? "--do-chart-extraction" : "--no-do-chart-extraction"]
      }
    }

    if let abortOnError {
      args += [abortOnError ? "--abort-on-error" : "--no-abort-on-error"]
    }

    if let verbose {
      for _ in 0 ..< verbose {
        args += ["-v"]
      }
    }

    return args
  }
}
