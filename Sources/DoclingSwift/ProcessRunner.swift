import Foundation

public enum ProcessOutputLine: Sendable {
  case stdout(String)
  case stderr(String)
}

struct CollectedOutput: Sendable {
  let stdout: String
  let stderr: String
  let exitCode: Int32
}

enum ProcessRunner {
  static func runCollecting(
    executablePath: String,
    arguments: [String],
    environment: [String: String]? = nil,
  ) async throws -> CollectedOutput {
    try await withCheckedThrowingContinuation { continuation in
      let process = Process()
      process.executableURL = URL(fileURLWithPath: executablePath)
      process.arguments = arguments
      if let environment { process.environment = environment }

      let stdoutPipe = Pipe()
      let stderrPipe = Pipe()
      process.standardOutput = stdoutPipe
      process.standardError = stderrPipe

      do {
        try process.run()
      } catch {
        continuation.resume(throwing: DoclingError.executableNotFound(path: executablePath))
        return
      }

      let stdoutData = stdoutPipe.fileHandleForReading.readDataToEndOfFile()
      let stderrData = stderrPipe.fileHandleForReading.readDataToEndOfFile()

      process.waitUntilExit()

      let stdout = String(data: stdoutData, encoding: .utf8) ?? ""
      let stderr = String(data: stderrData, encoding: .utf8) ?? ""

      continuation.resume(returning: CollectedOutput(
        stdout: stdout,
        stderr: stderr,
        exitCode: process.terminationStatus,
      ))
    }
  }

  static func runStreaming(
    executablePath: String,
    arguments: [String],
    environment: [String: String]? = nil,
  ) throws -> (stream: AsyncStream<ProcessOutputLine>, waitForExit: @Sendable () async -> Int32) {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: executablePath)
    process.arguments = arguments
    if let environment { process.environment = environment }

    let stdoutPipe = Pipe()
    let stderrPipe = Pipe()
    process.standardOutput = stdoutPipe
    process.standardError = stderrPipe

    do {
      try process.run()
    } catch {
      throw DoclingError.executableNotFound(path: executablePath)
    }

    let stream = AsyncStream<ProcessOutputLine> { continuation in
      stdoutPipe.fileHandleForReading.readabilityHandler = { handle in
        let data = handle.availableData
        if data.isEmpty {
          stdoutPipe.fileHandleForReading.readabilityHandler = nil
        } else if let line = String(data: data, encoding: .utf8) {
          continuation.yield(.stdout(line))
        }
      }

      stderrPipe.fileHandleForReading.readabilityHandler = { handle in
        let data = handle.availableData
        if data.isEmpty {
          stderrPipe.fileHandleForReading.readabilityHandler = nil
        } else if let line = String(data: data, encoding: .utf8) {
          continuation.yield(.stderr(line))
        }
      }

      process.terminationHandler = { _ in
        continuation.finish()
      }
    }

    let waitForExit: @Sendable () async -> Int32 = {
      await withCheckedContinuation { continuation in
        if !process.isRunning {
          continuation.resume(returning: process.terminationStatus)
        } else {
          process.terminationHandler = { proc in
            continuation.resume(returning: proc.terminationStatus)
          }
        }
      }
    }

    return (stream, waitForExit)
  }
}
