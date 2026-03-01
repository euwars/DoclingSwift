@testable import DoclingSwift
import Testing

@Suite("Conversion Options Tests")
struct ConversionOptionsTests {
  @Test("DocumentSource filePath argument")
  func documentSourceFilePath() {
    let source = DocumentSource.filePath("/path/to/file.pdf")
    #expect(source.argument == "/path/to/file.pdf")
  }

  @Test("DocumentSource url argument")
  func documentSourceUrl() {
    let source = DocumentSource.url("https://example.com/doc.pdf")
    #expect(source.argument == "https://example.com/doc.pdf")
  }

  @Test("Default ConversionOptions has all nil values")
  func defaultOptionsAllNil() {
    let options = ConversionOptions()
    #expect(options.inputFormats == nil)
    #expect(options.outputFormats == nil)
    #expect(options.pipeline == nil)
    #expect(options.vlmModel == nil)
    #expect(options.vlmModelCustom == nil)
    #expect(options.asrModel == nil)
    #expect(options.asrModelCustom == nil)
    #expect(options.ocrEngine == nil)
    #expect(options.pageSegmentationMode == nil)
    #expect(options.tableMode == nil)
    #expect(options.pdfBackend == nil)
    #expect(options.device == nil)
    #expect(options.imageExportMode == nil)
    #expect(options.outputDirectory == nil)
    #expect(options.enrichment == nil)
    #expect(options.abortOnError == nil)
    #expect(options.verbose == nil)
  }

  @Test("All InputFormat cases have non-empty raw values")
  func inputFormatRawValues() {
    for format in InputFormat.allCases {
      #expect(!format.rawValue.isEmpty)
    }
  }

  @Test("All OutputFormat cases have non-empty raw values")
  func outputFormatRawValues() {
    for format in OutputFormat.allCases {
      #expect(!format.rawValue.isEmpty)
    }
  }

  @Test("All Pipeline cases have non-empty raw values")
  func pipelineRawValues() {
    for pipeline in Pipeline.allCases {
      #expect(!pipeline.rawValue.isEmpty)
    }
  }

  @Test("All VLMModel cases have non-empty raw values")
  func vlmModelRawValues() {
    for model in VLMModel.allCases {
      #expect(!model.rawValue.isEmpty)
    }
  }

  @Test("All ASRModel cases have non-empty raw values")
  func asrModelRawValues() {
    for model in ASRModel.allCases {
      #expect(!model.rawValue.isEmpty)
    }
  }

  @Test("All OCREngine cases have non-empty raw values")
  func ocrEngineRawValues() {
    for engine in OCREngine.allCases {
      #expect(!engine.rawValue.isEmpty)
    }
  }

  @Test("All Device cases have non-empty raw values")
  func deviceRawValues() {
    for device in Device.allCases {
      #expect(!device.rawValue.isEmpty)
    }
  }

  @Test("PageSegmentationMode range is 0 to 13")
  func psmRange() {
    let values = PageSegmentationMode.allCases.map(\.rawValue)
    #expect(values.min() == 0)
    #expect(values.max() == 13)
    #expect(values.count == 14)
  }

  @Test("EnrichmentOptions default values are all nil")
  func enrichmentDefaults() {
    let enrichment = EnrichmentOptions()
    #expect(enrichment.doCodeEnrichment == nil)
    #expect(enrichment.doFormulaEnrichment == nil)
    #expect(enrichment.doPictureClassification == nil)
    #expect(enrichment.doPictureDescription == nil)
    #expect(enrichment.doChartExtraction == nil)
  }

  @Test("InputFormat count is 17")
  func inputFormatCount() {
    #expect(InputFormat.allCases.count == 17)
  }

  @Test("OutputFormat count is 8")
  func outputFormatCount() {
    #expect(OutputFormat.allCases.count == 8)
  }
}
