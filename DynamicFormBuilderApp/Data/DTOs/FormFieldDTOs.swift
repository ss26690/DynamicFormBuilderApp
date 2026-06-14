import Foundation

protocol FormFieldDTOProtocol {
    var id: String { get }
    var order: Int { get }
    var type: String { get }
    var label: String? { get }
    var required: Bool { get }
    var errorMessage: String? { get }
    var condition: FieldConditionDTO? { get }
}

struct TextFieldDTO: Decodable, FormFieldDTOProtocol, Equatable {
    let id: String
    let order: Int
    let type: String
    let subtype: String?
    let label: String?
    let placeholder: String?
    let supportingText: String?
    let maxLength: Int?
    let defaultValue: String?
    let required: Bool
    let errorMessage: String?
    let validationPattern: String?
    let condition: FieldConditionDTO?

    enum CodingKeys: String, CodingKey {
        case id, order, type, subtype, label, placeholder, required, condition
        case supportingText = "supporting_text"
        case maxLength = "max_length"
        case defaultValue = "default_value"
        case errorMessage = "error_message"
        case validationPattern = "validation_pattern"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        order = try container.decode(Int.self, forKey: .order)
        type = try container.decode(String.self, forKey: .type)
        subtype = try container.decodeIfPresent(String.self, forKey: .subtype)
        label = try container.decodeIfPresent(String.self, forKey: .label)
        placeholder = try container.decodeIfPresent(String.self, forKey: .placeholder)
        supportingText = try container.decodeIfPresent(String.self, forKey: .supportingText)
        maxLength = try container.decodeIfPresent(Int.self, forKey: .maxLength)
        defaultValue = try container.decodeIfPresent(String.self, forKey: .defaultValue)
        required = try container.decodeIfPresent(Bool.self, forKey: .required) ?? false
        errorMessage = try container.decodeIfPresent(String.self, forKey: .errorMessage)
        validationPattern = try container.decodeIfPresent(String.self, forKey: .validationPattern)
        condition = try container.decodeIfPresent(FieldConditionDTO.self, forKey: .condition)
    }
}

struct DropdownFieldDTO: Decodable, FormFieldDTOProtocol, Equatable {
    let id: String
    let order: Int
    let type: String
    let label: String?
    let placeholder: String?
    let options: [FieldOptionDTO]
    let allowMultiple: Bool
    let defaultValue: String?
    let defaultValues: [String]?
    let required: Bool
    let errorMessage: String?
    let condition: FieldConditionDTO?

    enum CodingKeys: String, CodingKey {
        case id, order, type, label, placeholder, options, required, condition
        case allowMultiple = "allow_multiple"
        case defaultValue = "default_value"
        case defaultValues = "default_values"
        case errorMessage = "error_message"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        order = try container.decode(Int.self, forKey: .order)
        type = try container.decode(String.self, forKey: .type)
        label = try container.decodeIfPresent(String.self, forKey: .label)
        placeholder = try container.decodeIfPresent(String.self, forKey: .placeholder)
        options = try container.decodeIfPresent([FieldOptionDTO].self, forKey: .options) ?? []
        allowMultiple = try container.decodeIfPresent(Bool.self, forKey: .allowMultiple) ?? false
        defaultValue = try container.decodeIfPresent(String.self, forKey: .defaultValue)
        defaultValues = try container.decodeIfPresent([String].self, forKey: .defaultValues)
        required = try container.decodeIfPresent(Bool.self, forKey: .required) ?? false
        errorMessage = try container.decodeIfPresent(String.self, forKey: .errorMessage)
        condition = try container.decodeIfPresent(FieldConditionDTO.self, forKey: .condition)
    }
}

struct ToggleFieldDTO: Decodable, FormFieldDTOProtocol, Equatable {
    let id: String
    let order: Int
    let type: String
    let label: String?
    let defaultValue: Bool
    let required: Bool
    let errorMessage: String?
    let condition: FieldConditionDTO?

    enum CodingKeys: String, CodingKey {
        case id, order, type, label, required, condition
        case defaultValue = "default_value"
        case errorMessage = "error_message"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        order = try container.decode(Int.self, forKey: .order)
        type = try container.decode(String.self, forKey: .type)
        label = try container.decodeIfPresent(String.self, forKey: .label)
        defaultValue = try container.decodeIfPresent(Bool.self, forKey: .defaultValue) ?? false
        required = try container.decodeIfPresent(Bool.self, forKey: .required) ?? false
        errorMessage = try container.decodeIfPresent(String.self, forKey: .errorMessage)
        condition = try container.decodeIfPresent(FieldConditionDTO.self, forKey: .condition)
    }
}

struct CheckboxFieldDTO: Decodable, FormFieldDTOProtocol, Equatable {
    let id: String
    let order: Int
    let type: String
    let label: String?
    let options: [FieldOptionDTO]
    let defaultValues: [String]?
    let metadata: [String: String]?
    let clickableTextColor: String?
    let required: Bool
    let errorMessage: String?
    let condition: FieldConditionDTO?

    enum CodingKeys: String, CodingKey {
        case id, order, type, label, options, required, condition, metadata
        case defaultValues = "default_values"
        case errorMessage = "error_message"
        case clickableTextColor = "clickable_text_color"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        order = try container.decode(Int.self, forKey: .order)
        type = try container.decode(String.self, forKey: .type)
        label = try container.decodeIfPresent(String.self, forKey: .label)
        options = try container.decodeIfPresent([FieldOptionDTO].self, forKey: .options) ?? []
        defaultValues = try container.decodeIfPresent([String].self, forKey: .defaultValues)
        metadata = try container.decodeIfPresent([String: String].self, forKey: .metadata)
        clickableTextColor = try container.decodeIfPresent(String.self, forKey: .clickableTextColor)
        required = try container.decodeIfPresent(Bool.self, forKey: .required) ?? false
        errorMessage = try container.decodeIfPresent(String.self, forKey: .errorMessage)
        condition = try container.decodeIfPresent(FieldConditionDTO.self, forKey: .condition)
    }
}

struct UnknownFieldDTO: FormFieldDTOProtocol, Equatable {
    let id: String
    let order: Int
    let type: String
    let label: String?
    let required: Bool
    let errorMessage: String?
    let condition: FieldConditionDTO?

    init(id: String, order: Int, type: String, label: String? = nil) {
        self.id = id
        self.order = order
        self.type = type
        self.label = label
        self.required = false
        self.errorMessage = nil
        self.condition = nil
    }
}

enum FormFieldDTO: Equatable {
    case text(TextFieldDTO)
    case dropdown(DropdownFieldDTO)
    case toggle(ToggleFieldDTO)
    case checkbox(CheckboxFieldDTO)
    case unknown(UnknownFieldDTO)

    var base: any FormFieldDTOProtocol {
        switch self {
        case .text(let dto): dto
        case .dropdown(let dto): dto
        case .toggle(let dto): dto
        case .checkbox(let dto): dto
        case .unknown(let dto): dto
        }
    }
}

struct AnyFieldDTO: Decodable {
    let field: FormFieldDTO?

    enum CodingKeys: String, CodingKey {
        case type, id, order
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = (try? container.decode(String.self, forKey: .type)) ?? "UNKNOWN"
        let id = (try? container.decode(String.self, forKey: .id)) ?? UUID().uuidString
        let order = (try? container.decode(Int.self, forKey: .order)) ?? 0

        switch type {
        case "TEXT":
            field = try .text(TextFieldDTO(from: decoder))
        case "DROPDOWN":
            field = try .dropdown(DropdownFieldDTO(from: decoder))
        case "TOGGLE":
            field = try .toggle(ToggleFieldDTO(from: decoder))
        case "CHECKBOX":
            field = try .checkbox(CheckboxFieldDTO(from: decoder))
        default:
            field = .unknown(UnknownFieldDTO(id: id, order: order, type: type))
        }
    }
}

struct FormResponseDTO: Decodable {
    let theme: ThemeDTO
    let formTitle: String
    let fields: [AnyFieldDTO]

    enum CodingKeys: String, CodingKey {
        case theme
        case formTitle = "form_title"
        case fields
    }
}
