import Combine
import Foundation
import SwiftUI

final class AppContainer: ObservableObject {
    let formRepository: FormRepository
    let validationEngine: ValidationEngine
    let conditionEngine: ConditionEngine
    @Published var theme: AppTheme

    init(bundle: Bundle = .main) {
        let provider = LocalJSONFormDataProvider(bundle: bundle)
        self.formRepository = LocalFormRepository(provider: provider)
        self.validationEngine = ValidationEngine()
        self.conditionEngine = ConditionEngine()
        self.theme = AppTheme.defaultTheme
    }

    @MainActor
    func makeFormViewModel() -> FormViewModel {
        FormViewModel(
            repository: formRepository,
            validationEngine: validationEngine,
            conditionEngine: conditionEngine,
            onThemeLoaded: { [weak self] formTheme in
                self?.theme = AppTheme(formTheme: formTheme)
            }
        )
    }
}
