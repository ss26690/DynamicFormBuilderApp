import Foundation

final class ConditionEngine {
    func evaluateVisibility(fields: [FormField], states: [String: FieldState]) -> [String: Bool] {
        var visibility: [String: Bool] = [:]
        for field in fields {
            visibility[field.id] = isVisible(field: field, states: states)
        }
        return visibility
    }

    func evaluateEnabled(fields: [FormField], states: [String: FieldState]) -> [String: Bool] {
        var enabled: [String: Bool] = [:]
        for field in fields {
            enabled[field.id] = isEnabled(field: field, states: states)
        }
        return enabled
    }

    private func isVisible(field: FormField, states: [String: FieldState]) -> Bool {
        guard let condition = field.condition else { return true }
        let matches = evaluateCondition(condition, states: states)
        switch condition.action {
        case .show:
            return matches
        case .hide:
            return !matches
        case .enable, .disable, .unknown:
            return true
        }
    }

    private func isEnabled(field: FormField, states: [String: FieldState]) -> Bool {
        guard let condition = field.condition else { return true }
        let matches = evaluateCondition(condition, states: states)
        switch condition.action {
        case .enable:
            return matches
        case .disable:
            return !matches
        case .show, .hide, .unknown:
            return true
        }
    }

    private func evaluateCondition(_ condition: FieldCondition, states: [String: FieldState]) -> Bool {
        let state = states[condition.fieldId] ?? FieldState(value: .none)
        let actual = state.value

        switch (condition.expectedValue, actual) {
        case (.bool(let expected), .bool(let actualBool)):
            return expected == actualBool
        case (.string(let expected), .text(let actualText)):
            return expected == actualText
        case (.string(let expected), .singleSelection(let selection)):
            return expected == selection
        case (.int(let expected), .text(let actualText)):
            return Int(actualText) == expected
        case (.double(let expected), .text(let actualText)):
            return Double(actualText) == expected
        default:
            return false
        }
    }
}
