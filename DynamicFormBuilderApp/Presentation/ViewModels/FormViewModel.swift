import Combine
import Foundation

@MainActor
final class FormViewModel: ObservableObject {
    @Published private(set) var formDefinition: FormDefinition?
    @Published private(set) var fieldStates: [String: FieldState] = [:]
    @Published private(set) var visibilityMap: [String: Bool] = [:]
    @Published private(set) var enabledMap: [String: Bool] = [:]
    @Published private(set) var isLoading = false
    @Published private(set) var error: AppError?
    @Published private(set) var didAttemptSubmit = false

    private let repository: FormRepository
    private let validationEngine: ValidationEngine
    private let conditionEngine: ConditionEngine
    private let onThemeLoaded: (FormTheme) -> Void

    init(
        repository: FormRepository,
        validationEngine: ValidationEngine,
        conditionEngine: ConditionEngine,
        onThemeLoaded: @escaping (FormTheme) -> Void = { _ in }
    ) {
        self.repository = repository
        self.validationEngine = validationEngine
        self.conditionEngine = conditionEngine
        self.onThemeLoaded = onThemeLoaded
    }

    var sortedFields: [FormField] {
        formDefinition?.fields.sorted { $0.order < $1.order } ?? []
    }

    func isVisible(_ fieldId: String) -> Bool {
        visibilityMap[fieldId] ?? true
    }

    func isEnabled(_ fieldId: String) -> Bool {
        enabledMap[fieldId] ?? true
    }

    func shouldShowError(for fieldId: String) -> Bool {
        guard let state = fieldStates[fieldId], state.errorMessage != nil else { return false }
        return state.isDirty || didAttemptSubmit
    }

    func loadForm() async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            let definition = try await repository.fetchFormDefinition()
            formDefinition = definition
            onThemeLoaded(definition.theme)
            fieldStates = initialStates(for: definition.fields)
            refreshConditions()
        } catch let appError as AppError {
            error = appError
        } catch {
            self.error = ErrorMapper.map(error)
        }
    }

    func updateField(id: String, value: FieldValue) {
        var state = fieldStates[id] ?? FieldState(value: .none)
        state.value = value
        state.isDirty = true
        state.errorMessage = validationEngine.validate(
            value: value,
            rules: rules(for: id)
        )
        fieldStates[id] = state
        refreshConditions()
    }

    func toggleMultiSelect(fieldId: String, optionId: String) {
        let state = fieldStates[fieldId] ?? FieldState(value: .multiSelection([]))
        guard case .multiSelection(var ids) = state.value else { return }

        if ids.contains(optionId) {
            ids.removeAll { $0 == optionId }
        } else {
            ids.append(optionId)
        }

        updateField(id: fieldId, value: .multiSelection(ids))
    }

    @discardableResult
    func submit() -> Bool {
        didAttemptSubmit = true
        guard let fields = formDefinition?.fields else { return false }

        let errors = validationEngine.validateAll(states: fieldStates, fields: fields)
        for (fieldId, message) in errors {
            var state = fieldStates[fieldId] ?? FieldState(value: .none)
            state.errorMessage = message
            fieldStates[fieldId] = state
        }

        for field in fields where errors[field.id] == nil {
            var state = fieldStates[field.id] ?? FieldState(value: .none)
            state.errorMessage = nil
            fieldStates[field.id] = state
        }

        return errors.isEmpty
    }

    func resetForm() {
        guard let fields = formDefinition?.fields else { return }
        fieldStates = clearedStates(for: fields)
        didAttemptSubmit = false
        refreshConditions()
    }

    func bindingText(for fieldId: String, defaultValue: String = "") -> String {
        guard case .text(let value) = fieldStates[fieldId]?.value else { return defaultValue }
        return value
    }

    private func refreshConditions() {
        guard let fields = formDefinition?.fields else { return }
        visibilityMap = conditionEngine.evaluateVisibility(fields: fields, states: fieldStates)
        enabledMap = conditionEngine.evaluateEnabled(fields: fields, states: fieldStates)
    }

    private func rules(for fieldId: String) -> [AnyValidationRule] {
        guard let field = formDefinition?.fields.first(where: { $0.id == fieldId }) else { return [] }
        switch field {
        case .text(let model): return model.validationRules
        case .dropdown(let model): return model.validationRules
        case .toggle(let model): return model.validationRules
        case .checkbox(let model): return model.validationRules
        case .unknown: return []
        }
    }

    private func initialStates(for fields: [FormField]) -> [String: FieldState] {
        var states: [String: FieldState] = [:]
        for field in fields {
            switch field {
            case .text(let model):
                let rawDefault = model.defaultValue ?? ""
                var value: FieldValue = .text(rawDefault)
                var isDirty = false
                if let maxLength = model.maxLength, rawDefault.count > maxLength {
                    value = .text(String(rawDefault.prefix(maxLength)))
                    isDirty = true
                }
                states[model.id] = FieldState(value: value, isDirty: isDirty)
            case .dropdown(let model):
                if model.allowMultiple {
                    states[model.id] = FieldState(value: .multiSelection(model.defaultValues ?? []))
                } else {
                    states[model.id] = FieldState(value: .singleSelection(model.defaultValue))
                }
            case .toggle(let model):
                states[model.id] = FieldState(value: .bool(model.defaultValue))
            case .checkbox(let model):
                if model.isSingleConsent {
                    states[model.id] = FieldState(value: .bool(false))
                } else {
                    states[model.id] = FieldState(value: .multiSelection(model.defaultValues ?? []))
                }
            case .unknown:
                break
            }
        }
        return states
    }

    private func clearedStates(for fields: [FormField]) -> [String: FieldState] {
        var states: [String: FieldState] = [:]
        for field in fields {
            switch field {
            case .text(let model):
                states[model.id] = FieldState(value: .text(""))
            case .dropdown(let model):
                if model.allowMultiple {
                    states[model.id] = FieldState(value: .multiSelection([]))
                } else {
                    states[model.id] = FieldState(value: .singleSelection(nil))
                }
            case .toggle(let model):
                states[model.id] = FieldState(value: .bool(false))
            case .checkbox(let model):
                if model.isSingleConsent {
                    states[model.id] = FieldState(value: .bool(false))
                } else {
                    states[model.id] = FieldState(value: .multiSelection([]))
                }
            case .unknown:
                break
            }
        }
        return states
    }
}
