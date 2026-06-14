import Foundation

protocol FormRepository {
    func fetchFormDefinition() async throws -> FormDefinition
}

struct FormDTOMapper {
    private static let defaultRequiredMessage = "This field is required."

    static func map(_ dto: FormResponseDTO) -> FormDefinition {
        let theme = FormTheme(
            backgroundColor: dto.theme.backgroundColor,
            textColor: dto.theme.textColor,
            borderColor: dto.theme.borderColor,
            errorColor: dto.theme.errorColor,
            accentColor: dto.theme.accentColor
        )

        let fields = dto.fields.compactMap { anyField -> FormField? in
            guard let field = anyField.field else { return nil }
            return mapField(field)
        }
        .sorted { $0.order < $1.order }

        return FormDefinition(title: dto.formTitle, theme: theme, fields: fields)
    }

    private static func mapField(_ field: FormFieldDTO) -> FormField {
        switch field {
        case .text(let dto):
            return .text(TextFieldModel(
                id: dto.id,
                order: dto.order,
                subtype: TextFieldSubtype(raw: dto.subtype),
                label: dto.label,
                placeholder: dto.placeholder,
                supportingText: dto.supportingText,
                maxLength: dto.maxLength,
                defaultValue: dto.defaultValue,
                validationRules: buildRules(
                    required: dto.required,
                    errorMessage: dto.errorMessage,
                    maxLength: dto.maxLength,
                    validationPattern: dto.validationPattern
                ),
                condition: mapCondition(dto.condition)
            ))
        case .dropdown(let dto):
            return .dropdown(DropdownFieldModel(
                id: dto.id,
                order: dto.order,
                label: dto.label,
                placeholder: dto.placeholder,
                options: dto.options.map { FieldOption(id: $0.id, label: $0.label) },
                allowMultiple: dto.allowMultiple,
                defaultValue: dto.defaultValue,
                defaultValues: dto.defaultValues,
                validationRules: buildRules(required: dto.required, errorMessage: dto.errorMessage),
                condition: mapCondition(dto.condition)
            ))
        case .toggle(let dto):
            return .toggle(ToggleFieldModel(
                id: dto.id,
                order: dto.order,
                label: dto.label,
                defaultValue: dto.defaultValue,
                validationRules: buildRules(required: dto.required, errorMessage: dto.errorMessage),
                condition: mapCondition(dto.condition)
            ))
        case .checkbox(let dto):
            return .checkbox(CheckboxFieldModel(
                id: dto.id,
                order: dto.order,
                label: dto.label,
                options: dto.options.map { FieldOption(id: $0.id, label: $0.label) },
                defaultValues: dto.defaultValues,
                metadata: dto.metadata,
                clickableTextColor: dto.clickableTextColor,
                validationRules: buildRules(required: dto.required, errorMessage: dto.errorMessage),
                condition: mapCondition(dto.condition)
            ))
        case .unknown(let dto):
            return .unknown(id: dto.id, type: dto.type, order: dto.order)
        }
    }

    private static func mapCondition(_ dto: FieldConditionDTO?) -> FieldCondition? {
        guard let dto else { return nil }
        return FieldCondition(
            fieldId: dto.fieldId,
            op: ConditionOperator(raw: dto.op),
            expectedValue: ConditionExpectedValue(dto: dto.value),
            action: ConditionAction(raw: dto.action)
        )
    }

    private static func buildRules(
        required: Bool,
        errorMessage: String?,
        maxLength: Int? = nil,
        validationPattern: String? = nil
    ) -> [AnyValidationRule] {
        var rules: [AnyValidationRule] = []
        if required {
            rules.append(AnyValidationRule(RequiredRule(
                errorMessage: errorMessage ?? defaultRequiredMessage
            )))
        }
        if let maxLength {
            rules.append(AnyValidationRule(MaxLengthRule(
                maxLength: maxLength,
                errorMessage: "Must be at most \(maxLength) characters."
            )))
        }
        if let validationPattern {
            rules.append(AnyValidationRule(RegexRule(
                pattern: validationPattern,
                errorMessage: errorMessage ?? "Invalid format."
            )))
        }
        return rules
    }
}

struct LocalFormRepository: FormRepository {
    private let provider: FormDataProvider
    private let decoder: JSONDecoder

    init(provider: FormDataProvider, decoder: JSONDecoder = JSONDecoder()) {
        self.provider = provider
        self.decoder = decoder
    }

    func fetchFormDefinition() async throws -> FormDefinition {
        do {
            let data = try await provider.loadFormData()
            let dto = try decoder.decode(FormResponseDTO.self, from: data)
            return FormDTOMapper.map(dto)
        } catch let error as AppError {
            throw error
        } catch {
            throw ErrorMapper.map(error)
        }
    }
}
