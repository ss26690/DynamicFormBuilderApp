import SwiftUI

protocol FieldViewFactory {
    associatedtype FieldView: View
    @ViewBuilder
    func makeView(for field: FormField, viewModel: FormViewModel) -> FieldView
}

struct DefaultFieldViewFactory: FieldViewFactory {
    @ViewBuilder
    func makeView(for field: FormField, viewModel: FormViewModel) -> some View {
        switch field {
        case .text(let model):
            TextFieldView(viewModel: viewModel, model: model)
        case .dropdown(let model):
            DropdownFieldView(viewModel: viewModel, model: model)
        case .toggle(let model):
            ToggleFieldView(viewModel: viewModel, model: model)
        case .checkbox(let model):
            CheckboxFieldView(viewModel: viewModel, model: model)
        case .unknown:
            EmptyView()
        }
    }
}
