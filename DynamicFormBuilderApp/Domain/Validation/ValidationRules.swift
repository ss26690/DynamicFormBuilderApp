import Foundation

protocol ValidationRule {
    var errorMessage: String { get }
    func validate(_ value: FieldValue) -> Bool
}

struct AnyValidationRule: ValidationRule, Equatable {
    private let _errorMessage: String
    private let _validate: (FieldValue) -> Bool

    var errorMessage: String { _errorMessage }

    init<R: ValidationRule>(_ rule: R) {
        _errorMessage = rule.errorMessage
        _validate = rule.validate
    }

    func validate(_ value: FieldValue) -> Bool {
        _validate(value)
    }

    static func == (lhs: AnyValidationRule, rhs: AnyValidationRule) -> Bool {
        lhs.errorMessage == rhs.errorMessage
    }
}

struct RequiredRule: ValidationRule, Equatable {
    let errorMessage: String

    func validate(_ value: FieldValue) -> Bool {
        switch value {
        case .text(let string):
            return !string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .bool(let bool):
            return bool
        case .singleSelection(let id):
            return id != nil
        case .multiSelection(let ids):
            return !ids.isEmpty
        case .none:
            return false
        }
    }
}

struct MaxLengthRule: ValidationRule, Equatable {
    let maxLength: Int
    let errorMessage: String

    func validate(_ value: FieldValue) -> Bool {
        guard case .text(let string) = value else { return true }
        return string.count <= maxLength
    }
}

struct MinLengthRule: ValidationRule, Equatable {
    let minLength: Int
    let errorMessage: String

    func validate(_ value: FieldValue) -> Bool {
        guard case .text(let string) = value else { return true }
        return string.count >= minLength
    }
}

struct RegexRule: ValidationRule, Equatable {
    let pattern: String
    let errorMessage: String

    func validate(_ value: FieldValue) -> Bool {
        guard case .text(let string) = value else { return true }
        return string.range(of: pattern, options: .regularExpression) != nil
    }
}

struct NumericRangeRule: ValidationRule, Equatable {
    let minimum: Double?
    let maximum: Double?
    let errorMessage: String

    func validate(_ value: FieldValue) -> Bool {
        guard case .text(let string) = value,
              let number = Double(string) else { return true }
        if let minimum, number < minimum { return false }
        if let maximum, number > maximum { return false }
        return true
    }
}

final class ValidationEngine {
    func validate(value: FieldValue, rules: [AnyValidationRule]) -> String? {
        for rule in rules where !rule.validate(value) {
            return rule.errorMessage
        }
        return nil
    }

    func validateAll(states: [String: FieldState], fields: [FormField]) -> [String: String] {
        var errors: [String: String] = [:]
        for field in fields {
            guard case .unknown = field else {
                let state = states[field.id] ?? FieldState(value: .none)
                let rules = validationRules(for: field)
                if let message = validate(value: state.value, rules: rules) {
                    errors[field.id] = message
                }
                continue
            }
        }
        return errors
    }

    private func validationRules(for field: FormField) -> [AnyValidationRule] {
        switch field {
        case .text(let model): model.validationRules
        case .dropdown(let model): model.validationRules
        case .toggle(let model): model.validationRules
        case .checkbox(let model): model.validationRules
        case .unknown: []
        }
    }
}
