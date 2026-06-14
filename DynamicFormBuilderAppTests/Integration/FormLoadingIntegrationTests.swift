import XCTest
@testable import DynamicFormBuilderApp

@MainActor
final class FormLoadingIntegrationTests: XCTestCase {
    func test_endToEnd_loadAllInOnePayload() async throws {
        let scenario = FormFlowScenario(
            fixtureName: "allInOnePayload",
            expectedTitle: "Campaign Setup",
            expectedRenderableFieldCount: 6,
            expectsSubmitSuccessAfterFill: false
        )
        let json = try TestFixtures.loadJSON(named: scenario.fixtureName)
        let viewModel = FormFlowHarness.makeViewModel(json: json)

        await viewModel.loadForm()
        XCTAssertEqual(viewModel.formDefinition?.title, scenario.expectedTitle)
        XCTAssertNil(viewModel.error)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(
            viewModel.fieldStates["campaign_name"]?.value,
            .text(String("Summer Sale 2026 - Extended Promotional Edition".prefix(20)))
        )
    }
}
