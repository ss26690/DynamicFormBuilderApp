import SwiftUI

struct DropdownFieldView: View {
    @Environment(\.appTheme) private var theme
    @ObservedObject var viewModel: FormViewModel
    let model: DropdownFieldModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let label = model.label {
                FieldLabel(text: label, required: model.validationRules.indicatesRequired(for: .singleSelection(nil)))
            }

            if model.options.isEmpty {
                Text("No options available")
                    .font(.body)
                    .foregroundStyle(theme.textColor.opacity(0.6))
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(theme.backgroundColor.opacity(0.5))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(theme.borderColor, lineWidth: 1)
                    )
            } else if model.allowMultiple {
                multiSelectMenu
            } else {
                singleSelectPicker
            }

            if viewModel.shouldShowError(for: model.id),
               let message = viewModel.fieldStates[model.id]?.errorMessage {
                FieldError(message: message)
            }
        }
    }

    private var borderColor: Color {
        viewModel.shouldShowError(for: model.id) ? theme.errorColor : theme.borderColor
    }

    private var singleSelectPicker: some View {
        Menu {
            ForEach(model.options) { option in
                Button(option.label) {
                    viewModel.updateField(id: model.id, value: .singleSelection(option.id))
                }
            }
        } label: {
            HStack {
                Text(selectedSingleLabel)
                    .foregroundStyle(theme.textColor)
                Spacer()
                Image(systemName: "chevron.down")
                    .foregroundStyle(theme.textColor.opacity(0.6))
            }
            .padding(12)
            .background(theme.backgroundColor)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(borderColor, lineWidth: 1)
            )
        }
        .disabled(!viewModel.isEnabled(model.id))
    }

    private var multiSelectMenu: some View {
        Menu {
            ForEach(model.options) { option in
                Button {
                    viewModel.toggleMultiSelect(fieldId: model.id, optionId: option.id)
                } label: {
                    Label(option.label, systemImage: isSelected(option.id) ? "checkmark" : "")
                }
            }
        } label: {
            HStack {
                Text(selectedMultiLabel)
                    .foregroundStyle(theme.textColor)
                Spacer()
                Image(systemName: "chevron.down")
                    .foregroundStyle(theme.textColor.opacity(0.6))
            }
            .padding(12)
            .background(theme.backgroundColor)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(borderColor, lineWidth: 1)
            )
        }
        .disabled(!viewModel.isEnabled(model.id))
    }

    private var selectedSingleLabel: String {
        guard case .singleSelection(let id) = viewModel.fieldStates[model.id]?.value,
              let id,
              let option = model.options.first(where: { $0.id == id }) else {
            return model.placeholder ?? "Select an option"
        }
        return option.label
    }

    private var selectedMultiLabel: String {
        guard case .multiSelection(let ids) = viewModel.fieldStates[model.id]?.value else {
            return model.placeholder ?? "Select options"
        }
        if ids.isEmpty { return model.placeholder ?? "Select options" }
        let labels = model.options.filter { ids.contains($0.id) }.map(\.label)
        return labels.joined(separator: ", ")
    }

    private func isSelected(_ optionId: String) -> Bool {
        guard case .multiSelection(let ids) = viewModel.fieldStates[model.id]?.value else { return false }
        return ids.contains(optionId)
    }
}
