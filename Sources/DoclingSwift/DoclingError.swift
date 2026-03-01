import Foundation

public enum DoclingError: Error, Sendable {
  case executableNotFound(path: String)
  case conversionFailed(exitCode: Int32, stderr: String)
  case processTerminated(signal: Int32)
  case invalidSource(description: String)
  case ioError(underlying: String)
}
