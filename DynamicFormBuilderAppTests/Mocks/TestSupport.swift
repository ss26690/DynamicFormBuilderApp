import Foundation
@testable import DynamicFormBuilderApp

struct MockFormDataProvider: FormDataProvider {
    let json: String
    var shouldThrowFileNotFound = false

    func loadFormData() async throws -> Data {
        if shouldThrowFileNotFound {
            throw AppError.fileNotFound
        }
        guard let data = json.data(using: .utf8) else {
            throw AppError.invalidJSON
        }
        return data
    }
}

final class MockFormRepository: FormRepository {
    let fixture: FormDefinition
    var shouldThrow = false

    init(fixture: FormDefinition) {
        self.fixture = fixture
    }

    func fetchFormDefinition() async throws -> FormDefinition {
        if shouldThrow {
            throw AppError.invalidJSON
        }
        return fixture
    }
}

enum TestFixtures {
    static func loadJSON(named name: String) throws -> String {
        let bundle = Bundle(for: BundleToken.self)
        guard let url = bundle.url(forResource: name, withExtension: "json") else {
            throw AppError.fileNotFound
        }
        return try String(contentsOf: url, encoding: .utf8)
    }

    static var basePayloadJSON: String {
        get throws { try loadJSON(named: "basePayload") }
    }

    static var allInOnePayloadJSON: String {
        get throws { try loadJSON(named: "allInOnePayload") }
    }

    static var campaignSetupJSON: String {
        get throws { try loadJSON(named: "campaignSetup") }
    }

    /// All JSON fixture file names (without extension) in the test bundle.
    static var allFixtureNames: [String] {
        FormFlowRegistry.scenarios.map(\.fixtureName)
    }

    static func decodeForm(from json: String) throws -> FormDefinition {
        let data = Data(json.utf8)
        let dto = try JSONDecoder().decode(FormResponseDTO.self, from: data)
        return FormDTOMapper.map(dto)
    }
}

private final class BundleToken {}
