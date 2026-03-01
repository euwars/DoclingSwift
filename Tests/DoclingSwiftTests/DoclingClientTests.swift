@testable import DoclingSwift
import Testing

@Suite("DoclingClient Tests")
struct DoclingClientTests {
  @Test("Default client uses 'docling' path")
  func defaultClientPath() {
    let client = DoclingClient()
    let args = client.buildFullArguments(
      sources: [.filePath("test.pdf")],
      options: ConversionOptions(),
    )
    #expect(args == ["--input", "test.pdf"])
  }

  @Test("Custom path client")
  func customPathClient() {
    let client = DoclingClient(doclingPath: "/usr/local/bin/docling")
    let args = client.buildFullArguments(
      sources: [.filePath("test.pdf")],
      options: ConversionOptions(),
    )
    #expect(args == ["--input", "test.pdf"])
  }

  @Test("Empty sources throws invalidSource error")
  func emptySourcesthrows() async {
    let client = DoclingClient()
    await #expect(throws: DoclingError.self) {
      try await client.convert(sources: [])
    }
  }

  @Test("Non-existent executable path throws error")
  func nonExistentExecutable() async {
    let client = DoclingClient(doclingPath: "/nonexistent/path/to/docling")
    await #expect(throws: DoclingError.self) {
      try await client.convert(source: .filePath("test.pdf"))
    }
  }

  @Test("Full argument assembly with options and sources")
  func fullArgumentAssembly() {
    let client = DoclingClient()
    let options = ConversionOptions(
      outputFormats: [.md, .json],
      pipeline: .standard,
      outputDirectory: "/tmp/output",
    )
    let args = client.buildFullArguments(
      sources: [.filePath("doc1.pdf"), .url("https://example.com/doc.pdf")],
      options: options,
    )

    #expect(args == [
      "--to", "md",
      "--to", "json",
      "--pipeline", "standard",
      "--output", "/tmp/output",
      "--input", "doc1.pdf",
      "--input", "https://example.com/doc.pdf",
    ])
  }

  @Test("Single source builds correct arguments")
  func singleSourceArguments() {
    let client = DoclingClient()
    let args = client.buildFullArguments(
      sources: [.url("https://example.com/paper.pdf")],
      options: ConversionOptions(outputFormats: [.text]),
    )
    #expect(args == ["--to", "text", "--input", "https://example.com/paper.pdf"])
  }
}
