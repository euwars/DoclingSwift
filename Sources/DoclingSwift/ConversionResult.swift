public struct ConversionResult: Sendable {
  public let stdout: String
  public let stderr: String
  public let exitCode: Int32
  public let outputDirectory: String?

  public init(stdout: String, stderr: String, exitCode: Int32, outputDirectory: String?) {
    self.stdout = stdout
    self.stderr = stderr
    self.exitCode = exitCode
    self.outputDirectory = outputDirectory
  }
}
