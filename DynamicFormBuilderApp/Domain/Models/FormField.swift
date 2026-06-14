import Foundation

enum TextFieldSubtype: String, Equatable {
    case plain = "PLAIN"
    case multiline = "MULTILINE"
    case number = "NUMBER"
    case uri = "URI"
    case secure = "SECURE"
    case unknown

    init(raw: String?) {
        guard let raw, let value = TextFieldSubtype(rawValue: raw) else {
            self = .unknown
            return
        }
        self = value
    }
}

struct TextFieldModel: Equatable, Identifiable {
    let id: String
    let order: Int
    let subtype: TextFieldSubtype
    let label: String?
    let placeholder: String?
    let supportingText: String?
    let maxLength: Int?
    let defaultValue: String?
    let validationRules: [AnyValidationRule]
    let condition: FieldCondition?
}

struct DropdownFieldModel: Equatable, Identifiable {
    let id: String
    let order: Int
    let label: String?
    let placeholder: String?
    let options: [FieldOption]
    let allowMultiple: Bool
    let defaultValue: String?
    let defaultValues: [String]?
    let validationRules: [AnyValidationRule]
    let condition: FieldCondition?
}

struct ToggleFieldModel: Equatable, Identifiable {
    let id: String
    let order: Int
    let label: String?
    let defaultValue: Bool
    let validationRules: [AnyValidationRule]
    let condition: FieldCondition?
}

struct CheckboxFieldModel: Equatable, Identifiable {
    let id: String
    let order: Int
    let label: String?
    let options: [FieldOption]
    let defaultValues: [String]?
    let metadata: [String: String]?
    let clickableTextColor: String?
    let validationRules: [AnyValidationRule]
    let condition: FieldCondition?

    var isSingleConsent: Bool { options.isEmpty }
}

enum FormField: Identifiable, Equatable {
    case text(TextFieldModel)
    case dropdown(DropdownFieldModel)
    case toggle(ToggleFieldModel)
    case checkbox(CheckboxFieldModel)
    case unknown(id: String, type: String, order: Int)

    var id: String {
        switch self {
        case .text(let model): model.id
        case .dropdown(let model): model.id
        case .toggle(let model): model.id
        case .checkbox(let model): model.id
        case .unknown(let id, _, _): id
        }
    }

    var order: Int {
        switch self {
        case .text(let model): model.order
        case .dropdown(let model): model.order
        case .toggle(let model): model.order
        case .checkbox(let model): model.order
        case .unknown(_, _, let order): order
        }
    }

    var condition: FieldCondition? {
        switch self {
        case .text(let model): model.condition
        case .dropdown(let model): model.condition
        case .toggle(let model): model.condition
        case .checkbox(let model): model.condition
        case .unknown: nil
        }
    }
}

struct FormDefinition: Equatable {
    let title: String
    let theme: FormTheme
    let fields: [FormField]
}
