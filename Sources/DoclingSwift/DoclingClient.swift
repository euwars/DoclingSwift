import Foundation

public struct DoclingClient: Sendable {
  private let doclingPath: String
  private let environment: [String: String]?

  /// Creates a new DoclingClient.
  ///
  /// - Parameters:
  ///   - doclingPath: Path to the `docling` executable. Defaults to `"docling"` (resolved via PATH).
  ///   - environment: Extra environment variables passed to the docling process.
  ///     These are merged on top of the current process environment.
  ///     Useful for `HF_TOKEN`, `OMP_NUM_THREADS`, `DOCLING_ARTIFACTS_PATH`, etc.
  public init(doclingPath: String = "docling", environment: [String: String]? = nil) {
    self.doclingPath = doclingPath
    self.environment = environment
  }

  /// Creates a new DoclingClient by loading extra environment variables from a `.env` file.
  ///
  /// The `.env` file uses `KEY=VALUE` format, one per line. Lines starting with `#` are ignored.
  /// These variables are merged on top of the current process environment.
  ///
  /// - Parameters:
  ///   - doclingPath: Path to the `docling` executable.
  ///   - envFilePath: Path to the `.env` file.
  public init(doclingPath: String = "docling", envFilePath: String) throws {
    self.doclingPath = doclingPath
    environment = try Self.loadEnvFile(at: envFilePath)
  }

  private static func loadEnvFile(at path: String) throws -> [String: String] {
    let contents: String
    do {
      contents = try String(contentsOfFile: path, encoding: .utf8)
    } catch {
      throw DoclingError.ioError(underlying: "Failed to read .env file at \(path): \(error.localizedDescription)")
    }

    var env: [String: String] = [:]
    for line in contents.components(separatedBy: .newlines) {
      let trimmed = line.trimmingCharacters(in: .whitespaces)
      if trimmed.isEmpty || trimmed.hasPrefix("#") { continue }
      guard let eqIndex = trimmed.firstIndex(of: "=") else { continue }
      let key = String(trimmed[trimmed.startIndex ..< eqIndex]).trimmingCharacters(in: .whitespaces)
      var value = String(trimmed[trimmed.index(after: eqIndex)...]).trimmingCharacters(in: .whitespaces)
      // Strip surrounding quotes
      if (value.hasPrefix("\"") && value.hasSuffix("\"")) ||
        (value.hasPrefix("'") && value.hasSuffix("'"))
      {
        value = String(value.dropFirst().dropLast())
      }
      if !key.isEmpty {
        env[key] = value
      }
    }
    return env
  }

  public func convert(
    source: DocumentSource,
    options: ConversionOptions = ConversionOptions(),
  ) async throws -> ConversionResult {
    try await convert(sources: [source], options: options)
  }

  public func convert(
    sources: [DocumentSource],
    options: ConversionOptions = ConversionOptions(),
  ) async throws -> ConversionResult {
    guard !sources.isEmpty else {
      throw DoclingError.invalidSource(description: "No sources provided")
    }

    let resolvedPath = try resolveExecutablePath()
    let arguments = buildFullArguments(sources: sources, options: options)

    let output = try await ProcessRunner.runCollecting(
      executablePath: resolvedPath,
      arguments: arguments,
      environment: mergedEnvironment(),
    )

    if output.exitCode != 0 {
      throw DoclingError.conversionFailed(
        exitCode: output.exitCode,
        stderr: output.stderr,
      )
    }

    return ConversionResult(
      stdout: output.stdout,
      stderr: output.stderr,
      exitCode: output.exitCode,
      outputDirectory: options.outputDirectory,
    )
  }

  public func convertStreaming(
    source: DocumentSource,
    options: ConversionOptions = ConversionOptions(),
  ) throws -> (stream: AsyncStream<ProcessOutputLine>, waitForExit: @Sendable () async -> Int32) {
    let resolvedPath = try resolveExecutablePath()
    let arguments = buildFullArguments(sources: [source], options: options)

    return try ProcessRunner.runStreaming(
      executablePath: resolvedPath,
      arguments: arguments,
      environment: mergedEnvironment(),
    )
  }

  public func verifyInstallation() async throws -> String {
    let resolvedPath = try resolveExecutablePath()
    let output = try await ProcessRunner.runCollecting(
      executablePath: resolvedPath,
      arguments: ["--version"],
      environment: mergedEnvironment(),
    )

    if output.exitCode != 0 {
      throw DoclingError.conversionFailed(
        exitCode: output.exitCode,
        stderr: output.stderr,
      )
    }

    return output.stdout.trimmingCharacters(in: .whitespacesAndNewlines)
  }

  private func mergedEnvironment() -> [String: String]? {
    guard let environment, !environment.isEmpty else { return nil }
    var merged = ProcessInfo.processInfo.environment
    for (key, value) in environment {
      merged[key] = value
    }
    return merged
  }

  private func resolveExecutablePath() throws -> String {
    if doclingPath.contains("/") {
      guard FileManager.default.isExecutableFile(atPath: doclingPath) else {
        throw DoclingError.executableNotFound(path: doclingPath)
      }
      return doclingPath
    }

    // For bare command names, let Process resolve via PATH
    return doclingPath
  }

  package func buildFullArguments(sources: [DocumentSource], options: ConversionOptions) -> [String] {
    var args = options.buildArguments()
    for source in sources {
      args += ["--input", source.argument]
    }
    return args
  }
}
