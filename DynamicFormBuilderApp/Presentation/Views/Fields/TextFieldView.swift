import SwiftUI

struct TextFieldView: View {
    @Environment(\.appTheme) private var theme
    @ObservedObject var viewModel: FormViewModel
    let model: TextFieldModel

    @State private var text: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let label = model.label {
                FieldLabel(text: label, required: model.validationRules.indicatesRequired(for: .text("")))
            }

            fieldInput
                .padding(12)
                .background(theme.backgroundColor)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(borderColor, lineWidth: 1)
                )

            if let supportingText = model.supportingText {
                Text(supportingText)
                    .font(.caption)
                    .foregroundStyle(theme.textColor.opacity(0.7))
            }

            if let maxLength = model.maxLength {
                CharacterCounter(current: text.count, max: maxLength)
            }

            if viewModel.shouldShowError(for: model.id),
               let message = viewModel.fieldStates[model.id]?.errorMessage {
                FieldError(message: message)
            }
        }
        .onAppear {
            text = currentText
        }
        .onChange(of: viewModel.fieldStates[model.id]?.value) { _ in
            text = currentText
        }
    }

    private var currentText: String {
        if case .text(let value) = viewModel.fieldStates[model.id]?.value {
            return value
        }
        return model.defaultValue ?? ""
    }

    private var borderColor: Color {
        viewModel.shouldShowError(for: model.id) ? theme.errorColor : theme.borderColor
    }

    @ViewBuilder
    private var fieldInput: some View {
        switch model.subtype {
        case .multiline:
            TextEditor(text: $text)
                .foregroundStyle(theme.textColor)
                .frame(minHeight: 100)
                .onChange(of: text) { newValue in
                    applyTextChange(newValue)
                }
        case .secure:
            SecureField(model.placeholder ?? "", text: $text)
                .foregroundStyle(theme.textColor)
                .onChange(of: text) { newValue in
                    applyTextChange(newValue)
                }
        case .number:
            TextField(model.placeholder ?? "", text: $text)
                .keyboardType(.decimalPad)
                .foregroundStyle(theme.textColor)
                .onChange(of: text) { newValue in
                    applyTextChange(newValue)
                }
        case .uri:
            TextField(model.placeholder ?? "", text: $text)
                .keyboardType(.URL)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .foregroundStyle(theme.textColor)
                .onChange(of: text) { newValue in
                    applyTextChange(newValue)
                }
        default:
            TextField(model.placeholder ?? "", text: $text)
                .foregroundStyle(theme.textColor)
                .onChange(of: text) { newValue in
                    applyTextChange(newValue)
                }
        }
    }

    private func applyTextChange(_ newValue: String) {
        var updated = newValue
        if let maxLength = model.maxLength, updated.count > maxLength {
            updated = String(updated.prefix(maxLength))
            text = updated
        }
        viewModel.updateField(id: model.id, value: .text(updated))
    }
}
