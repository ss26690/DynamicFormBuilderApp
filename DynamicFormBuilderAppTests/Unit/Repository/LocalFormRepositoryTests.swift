import XCTest
@testable import DynamicFormBuilderApp

final class LocalFormRepositoryTests: XCTestCase {
    func test_repository_withValidJSON_returnsDomainModel() async throws {
        let json = try TestFixtures.basePayloadJSON
        let provider = MockFormDataProvider(json: json)
        let repo = LocalFormRepository(provider: provider)
        let form = try await repo.fetchFormDefinition()
        XCTAssertEqual(form.title, "Campaign Setup")
        XCTAssertEqual(form.fields.count, 4)
    }

    func test_repository_withInvalidJSON_throwsAppError() async {
        let provider = MockFormDataProvider(json: "not json")
        let repo = LocalFormRepository(provider: provider)
        do {
            _ = try await repo.fetchFormDefinition()
            XCTFail("Should have thrown")
        } catch let error as AppError {
            XCTAssertEqual(error, .invalidJSON)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_repository_mapsUnknownField() async throws {
        let json = try TestFixtures.allInOnePayloadJSON
        let provider = MockFormDataProvider(json: json)
        let repo = LocalFormRepository(provider: provider)
        let form = try await repo.fetchFormDefinition()
        XCTAssertTrue(form.fields.contains(where: {
            if case .unknown(_, let type, _) = $0 { return type == "COLOR_PICKER" }
            return false
        }))
    }
}
