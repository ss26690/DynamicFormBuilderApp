import Foundation

enum FieldValue: Equatable {
    case text(String)
    case bool(Bool)
    case singleSelection(String?)
    case multiSelection([String])
    case none
}
