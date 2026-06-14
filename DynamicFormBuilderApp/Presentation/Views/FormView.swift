import SwiftUI

struct FormView: View {
    @Environment(\.appTheme) private var theme
    @ObservedObject var viewModel: FormViewModel
    let factory: DefaultFieldViewFactory

    @State private var showSaveSuccess = false

    init(viewModel: FormViewModel, factory: DefaultFieldViewFactory = DefaultFieldViewFactory()) {
        self.viewModel = viewModel
        self.factory = factory
    }

    var body: some View {
        ZStack {
            theme.backgroundColor.ignoresSafeArea()

            Group {
                if viewModel.isLoading {
                    ProgressView()
                        .tint(theme.accentColor)
                } else if let error = viewModel.error {
                    errorView(error)
                } else {
                    formContent
                }
            }
        }
        .task {
            await viewModel.loadForm()
        }
        .alert("Saved", isPresented: $showSaveSuccess) {
            Button("OK", role: .cancel) {
//                viewModel.resetForm()
            }
        } message: {
            Text("Form submitted successfully.")
        }
    }

    private var formContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if let title = viewModel.formDefinition?.title {
                    Text(title)
                        .font(.title2.bold())
                        .foregroundStyle(theme.textColor)
                }

                ForEach(viewModel.sortedFields) { field in
                    if viewModel.isVisible(field.id) {
                        factory.makeView(for: field, viewModel: viewModel)
                    }
                }

                SaveButton {
                    if viewModel.submit() {
                        showSaveSuccess = true
                    }
                }
            }
            .padding()
        }
    }

    private func errorView(_ error: AppError) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(theme.errorColor)
            Text("Failed to load form")
                .font(.headline)
                .foregroundStyle(theme.textColor)
            Text(errorDescription(error))
                .font(.subheadline)
                .foregroundStyle(theme.textColor.opacity(0.8))
                .multilineTextAlignment(.center)
            Button("Retry") {
                Task { await viewModel.loadForm() }
            }
            .buttonStyle(.borderedProminent)
            .tint(theme.accentColor)
        }
        .padding()
    }

    private func errorDescription(_ error: AppError) -> String {
        switch error {
        case .invalidJSON:
            return "The form definition could not be parsed."
        case .fileNotFound:
            return "The form definition file was not found."
        case .decodingFailed(let message):
            return message
        }
    }
}
