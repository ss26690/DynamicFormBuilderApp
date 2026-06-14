import Foundation

struct FieldState: Equatable {
    var value: FieldValue
    var errorMessage: String?
    var isDirty: Bool = false
}
