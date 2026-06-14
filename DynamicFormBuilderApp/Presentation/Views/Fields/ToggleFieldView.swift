import SwiftUI

struct ToggleFieldView: View {
    @Environment(\.appTheme) private var theme
    @ObservedObject var viewModel: FormViewModel
    let model: ToggleFieldModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle(isOn: binding) {
                if let label = model.label {
                    Text(label)
                        .foregroundStyle(theme.textColor)
                }
            }
            .tint(theme.accentColor)
            .disabled(!viewModel.isEnabled(model.id))

            if viewModel.shouldShowError(for: model.id),
               let message = viewModel.fieldStates[model.id]?.errorMessage {
                FieldError(message: message)
            }
        }
    }

    private var binding: Binding<Bool> {
        Binding(
            get: {
                if case .bool(let value) = viewModel.fieldStates[model.id]?.value {
                    return value
                }
                return model.defaultValue
            },
            set: { newValue in
                viewModel.updateField(id: model.id, value: .bool(newValue))
            }
        )
    }
}
