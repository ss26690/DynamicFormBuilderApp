import XCTest
@testable import DynamicFormBuilderApp

@MainActor
final class FormViewModelTests: XCTestCase {
    func test_loadForm_populatesFieldStates() async throws {
        let fixture = try TestFixtures.decodeForm(from: TestFixtures.basePayloadJSON)
        let vm = FormViewModel(
            repository: MockFormRepository(fixture: fixture),
            validationEngine: ValidationEngine(),
            conditionEngine: ConditionEngine()
        )

        await vm.loadForm()
        XCTAssertNotNil(vm.fieldStates["campaign_name"])
    }

    func test_submit_withEmptyRequiredField_returnsErrors() async throws {
        let fixture = try TestFixtures.decodeForm(from: TestFixtures.basePayloadJSON)
        let vm = FormViewModel(
            repository: MockFormRepository(fixture: fixture),
            validationEngine: ValidationEngine(),
            conditionEngine: ConditionEngine()
        )

        await vm.loadForm()
        vm.updateField(id: "campaign_name", value: .text(""))
        vm.updateField(id: "destination_url", value: .text(""))
        let isValid = vm.submit()
        XCTAssertFalse(isValid)
        XCTAssertNotNil(vm.fieldStates["campaign_name"]?.errorMessage)
    }

    func test_defaultValue_prePopulatesState_truncatedWhenExceedsMaxLength() async throws {
        let fixture = try TestFixtures.decodeForm(from: TestFixtures.allInOnePayloadJSON)
        let vm = FormViewModel(
            repository: MockFormRepository(fixture: fixture),
            validationEngine: ValidationEngine(),
            conditionEngine: ConditionEngine()
        )

        await vm.loadForm()
        let state = vm.fieldStates["campaign_name"]
        XCTAssertEqual(state?.value, .text(String("Summer Sale 2026 - Extended Promotional Edition".prefix(20))))
        XCTAssertTrue(state?.isDirty ?? false)
    }

    func test_sortedFields_ordersByOrderProperty() async throws {
        let fixture = try TestFixtures.decodeForm(from: TestFixtures.allInOnePayloadJSON)
        let vm = FormViewModel(
            repository: MockFormRepository(fixture: fixture),
            validationEngine: ValidationEngine(),
            conditionEngine: ConditionEngine()
        )

        await vm.loadForm()
        let ids = vm.sortedFields.map(\.id)
        XCTAssertEqual(ids.first, "campaign_name")
    }

    func test_resetForm_clearsAllFieldValues() async throws {
        let fixture = try TestFixtures.decodeForm(from: TestFixtures.basePayloadJSON)
        let vm = FormViewModel(
            repository: MockFormRepository(fixture: fixture),
            validationEngine: ValidationEngine(),
            conditionEngine: ConditionEngine()
        )

        await vm.loadForm()
        vm.updateField(id: "campaign_name", value: .text("Summer Sale"))
        vm.updateField(id: "destination_url", value: .text("https://example.com"))
        vm.submit()

        vm.resetForm()

        XCTAssertEqual(vm.fieldStates["campaign_name"]?.value, .text(""))
        XCTAssertEqual(vm.fieldStates["destination_url"]?.value, .text(""))
        XCTAssertFalse(vm.didAttemptSubmit)
        XCTAssertNil(vm.fieldStates["campaign_name"]?.errorMessage)
    }
}
