import Foundation

enum AppError: Error, Equatable {
    case invalidJSON
    case fileNotFound
    case decodingFailed(String)
}
