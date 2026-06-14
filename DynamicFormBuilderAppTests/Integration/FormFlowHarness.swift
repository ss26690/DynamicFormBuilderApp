import Foundation
import XCTest
@testable import DynamicFormBuilderApp

/// Describes one JSON fixture and what the full app flow should do with it.
/// Add a new entry to `FormFlowRegistry.scenarios` when you drop a new file into `Fixtures/`.
struct FormFlowScenario: Identifiable {
    let id: String
    let fixtureName: String
    let expectedTitle: String
    let expectedRenderableFieldCount: Int
    /// After filling all fields with `FormFlowHarness.fillForSubmit`, should submit succeed?
    let expectsSubmitSuccessAfterFill: Bool
    let notes: String

    init(
        fixtureName: String,
        expectedTitle: String,
        expectedRenderableFieldCount: Int,
        expectsSubmitSuccessAfterFill: Bool,
        notes: String = ""
    ) {
        self.id = fixtureName
        self.fixtureName = fixtureName
        self.expectedTitle = expectedTitle
        self.expectedRenderableFieldCount = expectedRenderableFieldCount
        self.expectsSubmitSuccessAfterFill = expectsSubmitSuccessAfterFill
        self.notes = notes
    }
}

enum FormFlowRegistry {
    /// All JSON files under `DynamicFormBuilderAppTests/Fixtures/`.
    /// To test a new payload: add `yourForm.json` here and register a scenario below.
    static let scenarios: [FormFlowScenario] = [
        FormFlowScenario(
            fixtureName: "campaignSetup",
            expectedTitle: "Campaign Setup",
            expectedRenderableFieldCount: 4,
            expectsSubmitSuccessAfterFill: true,
            notes: "Sample campaign form — matches app Resources/form.json"
        ),
        FormFlowScenario(
            fixtureName: "basePayload",
            expectedTitle: "Campaign Setup",
            expectedRenderableFieldCount: 4,
            expectsSubmitSuccessAfterFill: false,
            notes: "billing_account has empty options so required dropdown cannot pass validation"
        ),
        FormFlowScenario(
            fixtureName: "allInOnePayload",
            expectedTitle: "Campaign Setup",
            expectedRenderableFieldCount: 6,
            expectsSubmitSuccessAfterFill: false,
            notes: "Hostile edge-case payload with unknown COLOR_PICKER and empty billing options"
        )
    ]
}

@MainActor
enum FormFlowHarness {
    static func makeViewModel(json: String) -> FormViewModel {
        let provider = MockFormDataProvider(json: json)
        let repository = LocalFormRepository(provider: provider)
        return FormViewModel(
            repository: repository,
            validationEngine: ValidationEngine(),
            conditionEngine: ConditionEngine()
        )
    }

    static func makeViewModelLoadingAppBundleForm() -> FormViewModel {
        let provider = LocalJSONFormDataProvider(bundle: .main)
        let repository = LocalFormRepository(provider: provider)
        return FormViewModel(
            repository: repository,
            validationEngine: ValidationEngine(),
            conditionEngine: ConditionEngine()
        )
    }

    /// Runs load → empty submit → fill → submit → reset (when submit succeeds).
    static func runFullFlow(
        scenario: FormFlowScenario,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async throws {
        let json = try TestFixtures.loadJSON(named: scenario.fixtureName)
        let viewModel = makeViewModel(json: json)

        // Step 1 — Load form (same path as FormView `.task { await loadForm() }`)
        await viewModel.loadForm()
        XCTAssertNil(viewModel.error, "Load failed for \(scenario.fixtureName): \(String(describing: viewModel.error))", file: file, line: line)
        XCTAssertFalse(viewModel.isLoading, file: file, line: line)
        XCTAssertEqual(viewModel.formDefinition?.title, scenario.expectedTitle, file: file, line: line)
        XCTAssertEqual(viewModel.sortedFields.count, scenario.expectedRenderableFieldCount, file: file, line: line)

        // Step 2 — Submit while empty should fail when required fields exist
        if hasRequiredFields(in: viewModel) {
            XCTAssertFalse(viewModel.submit(), "Empty submit should fail for \(scenario.fixtureName)", file: file, line: line)
        }

        // Step 3 — Fill every visible field with valid sample values
        fillForSubmit(viewModel)

        // Step 4 — Submit after fill
        let submitSucceeded = viewModel.submit()
        XCTAssertEqual(
            submitSucceeded,
            scenario.expectsSubmitSuccessAfterFill,
            "Submit expectation mismatch for \(scenario.fixtureName). \(scenario.notes)",
            file: file,
            line: line
        )

        // Step 5 — Reset after successful save (mirrors alert OK → resetForm)
        guard submitSucceeded else { return }

        viewModel.resetForm()
        assertFieldsCleared(viewModel, file: file, line: line)
        XCTAssertFalse(viewModel.didAttemptSubmit, file: file, line: line)
    }

    /// Loads whatever is currently in the app bundle `form.json`.
    /// Update `DynamicFormBuilderApp/Resources/form.json`, rebuild, and run this test.
    static func runAppBundleFormFlow(
        file: StaticString = #filePath,
        line: UInt = #line
    ) async throws {
        let viewModel = makeViewModelLoadingAppBundleForm()

        await viewModel.loadForm()
        XCTAssertNil(viewModel.error, "App form.json failed to load", file: file, line: line)
        XCTAssertNotNil(viewModel.formDefinition, file: file, line: line)
        XCTAssertFalse(viewModel.sortedFields.isEmpty, file: file, line: line)

        if hasRequiredFields(in: viewModel) {
            XCTAssertFalse(viewModel.submit(), file: file, line: line)
        }

        fillForSubmit(viewModel)
        let submitSucceeded = viewModel.submit()

        if submitSucceeded {
            viewModel.resetForm()
            assertFieldsCleared(viewModel, file: file, line: line)
        }
    }

    static func hasRequiredFields(in viewModel: FormViewModel) -> Bool {
        viewModel.sortedFields.contains { field in
            guard viewModel.isVisible(field.id) else { return false }
            switch field {
            case .text(let model):
                return model.validationRules.indicatesRequired(for: .text(""))
            case .dropdown(let model):
                return model.validationRules.indicatesRequired(for: .singleSelection(nil))
            case .toggle(let model):
                return model.validationRules.indicatesRequired(for: .bool(false))
            case .checkbox(let model):
                return model.validationRules.indicatesRequired(for: model.isSingleConsent ? .bool(false) : .multiSelection([]))
            case .unknown:
                return false
            }
        }
    }

    static func fillForSubmit(_ viewModel: FormViewModel) {
        for field in viewModel.sortedFields where viewModel.isVisible(field.id) {
            switch field {
            case .text:
                viewModel.updateField(id: field.id, value: .text(sampleText(for: field.id)))
            case .dropdown(let model):
                if model.allowMultiple {
                    let ids = model.defaultValues ?? model.options.map(\.id)
                    viewModel.updateField(id: field.id, value: .multiSelection(ids))
                } else if let first = model.options.first?.id {
                    viewModel.updateField(id: field.id, value: .singleSelection(first))
                }
            case .toggle:
                viewModel.updateField(id: field.id, value: .bool(true))
            case .checkbox(let model):
                if model.isSingleConsent {
                    viewModel.updateField(id: field.id, value: .bool(true))
                } else {
                    viewModel.updateField(id: field.id, value: .multiSelection(model.options.map(\.id)))
                }
            case .unknown:
                break
            }
        }
    }

    static func assertFieldsCleared(
        _ viewModel: FormViewModel,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        for field in viewModel.sortedFields {
            guard let state = viewModel.fieldStates[field.id] else { continue }
            XCTAssertFalse(state.isDirty, "\(field.id) should not be dirty after reset", file: file, line: line)
            XCTAssertNil(state.errorMessage, "\(field.id) should have no error after reset", file: file, line: line)

            switch field {
            case .text:
                XCTAssertEqual(state.value, .text(""), file: file, line: line)
            case .dropdown(let model):
                if model.allowMultiple {
                    XCTAssertEqual(state.value, .multiSelection([]), file: file, line: line)
                } else {
                    XCTAssertEqual(state.value, .singleSelection(nil), file: file, line: line)
                }
            case .toggle:
                XCTAssertEqual(state.value, .bool(false), file: file, line: line)
            case .checkbox(let model) where model.isSingleConsent:
                XCTAssertEqual(state.value, .bool(false), file: file, line: line)
            case .checkbox:
                XCTAssertEqual(state.value, .multiSelection([]), file: file, line: line)
            case .unknown:
                break
            }
        }
    }

    private static func sampleText(for fieldId: String) -> String {
        switch fieldId {
        case "daily_budget": return "100"
        case "destination_url": return "https://example.com"
        case "campaign_name": return "Summer Sale"
        default: return "Test Value"
        }
    }
}
