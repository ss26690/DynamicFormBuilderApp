import Foundation

enum ErrorMapper {
    static func map(_ error: Error) -> AppError {
        if let appError = error as? AppError {
            return appError
        }
        if error is DecodingError {
            return .invalidJSON
        }
        return .decodingFailed(error.localizedDescription)
    }
}
