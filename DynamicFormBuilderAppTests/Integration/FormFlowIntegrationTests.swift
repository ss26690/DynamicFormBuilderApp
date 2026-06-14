import XCTest
@testable import DynamicFormBuilderApp

@MainActor
final class FormFlowIntegrationTests: XCTestCase {

    // MARK: - One test per fixture (easy to run individually in Xcode)

    func test_flow_campaignSetup() async throws {
        let scenario = FormFlowRegistry.scenarios.first { $0.fixtureName == "campaignSetup" }!
        try await FormFlowHarness.runFullFlow(scenario: scenario)
    }

    func test_flow_basePayload() async throws {
        let scenario = FormFlowRegistry.scenarios.first { $0.fixtureName == "basePayload" }!
        try await FormFlowHarness.runFullFlow(scenario: scenario)
    }

    func test_flow_allInOnePayload() async throws {
        let scenario = FormFlowRegistry.scenarios.first { $0.fixtureName == "allInOnePayload" }!
        try await FormFlowHarness.runFullFlow(scenario: scenario)
    }

    // MARK: - Run every registered fixture in one shot

    func test_flow_allRegisteredFixtures() async throws {
        for scenario in FormFlowRegistry.scenarios {
            try await FormFlowHarness.runFullFlow(scenario: scenario)
        }
    }

    // MARK: - Current app bundle form.json (manual JSON swap workflow)

    /// Copy your latest JSON into `DynamicFormBuilderApp/Resources/form.json`, rebuild, then run this test.
    func test_flow_appBundleFormJSON() async throws {
        try await FormFlowHarness.runAppBundleFormFlow()
    }
}
