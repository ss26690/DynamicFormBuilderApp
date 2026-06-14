import SwiftUI

@main
struct DynamicFormBuilderAppApp: App {
    @StateObject private var container = AppContainer()

    var body: some Scene {
        WindowGroup {
            RootFormView(container: container)
        }
    }
}

private struct RootFormView: View {
    @ObservedObject var container: AppContainer
    @StateObject private var viewModel: FormViewModel

    init(container: AppContainer) {
        self.container = container
        _viewModel = StateObject(wrappedValue: container.makeFormViewModel())
    }

    var body: some View {
        FormView(viewModel: viewModel)
            .environment(\.appTheme, container.theme)
    }
}
