import Foundation

extension Array where Element == AnyValidationRule {
    func indicatesRequired(for fieldType: FieldValue) -> Bool {
        switch fieldType {
        case .text:
            return contains { !$0.validate(.text("")) }
        case .bool:
            return contains { !$0.validate(.bool(false)) }
        case .singleSelection:
            return contains { !$0.validate(.singleSelection(nil)) }
        case .multiSelection:
            return contains { !$0.validate(.multiSelection([])) }
        case .none:
            return contains { !$0.validate(.none) }
        }
    }
}
