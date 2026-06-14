import SwiftUI

struct CheckboxFieldView: View {
    @Environment(\.appTheme) private var theme
    @ObservedObject var viewModel: FormViewModel
    let model: CheckboxFieldModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if model.isSingleConsent {
                singleConsentRow
            } else {
                if let label = model.label {
                    FieldLabel(
                        text: label,
                        required: model.validationRules.indicatesRequired(for: .multiSelection([]))
                    )
                }
                multiOptionRows
            }

            if viewModel.shouldShowError(for: model.id),
               let message = viewModel.fieldStates[model.id]?.errorMessage {
                FieldError(message: message)
            }
        }
    }

    private var singleConsentRow: some View {
        Button {
            let current = consentChecked
            viewModel.updateField(id: model.id, value: .bool(!current))
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: consentChecked ? "checkmark.square.fill" : "square")
                    .foregroundStyle(consentChecked ? accentColor : theme.borderColor)
                Text(labelWithLinks)
                    .foregroundStyle(theme.textColor)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
        }
        .buttonStyle(.plain)
        .disabled(!viewModel.isEnabled(model.id))
    }

    private var multiOptionRows: some View {
        ForEach(model.options) { option in
            Button {
                viewModel.toggleMultiSelect(fieldId: model.id, optionId: option.id)
            } label: {
                HStack {
                    Image(systemName: isSelected(option.id) ? "checkmark.square.fill" : "square")
                        .foregroundStyle(isSelected(option.id) ? theme.accentColor : theme.borderColor)
                    Text(option.label)
                        .foregroundStyle(theme.textColor)
                    Spacer()
                }
            }
            .buttonStyle(.plain)
        }
        .disabled(!viewModel.isEnabled(model.id))
    }

    private var consentChecked: Bool {
        if case .bool(let value) = viewModel.fieldStates[model.id]?.value {
            return value
        }
        return false
    }

    private var accentColor: Color {
        if let hex = model.clickableTextColor {
            return Color(hex: hex)
        }
        return theme.accentColor
    }

    private var labelWithLinks: AttributedString {
        var attributed = AttributedString(model.label ?? "")
        guard let metadata = model.metadata else { return attributed }

        for (linkText, urlString) in metadata {
            guard let url = URL(string: urlString),
                  let range = attributed.range(of: linkText) else { continue }
            attributed[range].link = url
            attributed[range].foregroundColor = accentColor
        }
        return attributed
    }

    private func isSelected(_ optionId: String) -> Bool {
        guard case .multiSelection(let ids) = viewModel.fieldStates[model.id]?.value else { return false }
        return ids.contains(optionId)
    }
}
