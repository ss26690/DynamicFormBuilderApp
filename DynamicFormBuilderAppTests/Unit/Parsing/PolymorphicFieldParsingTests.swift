import XCTest
@testable import DynamicFormBuilderApp

final class PolymorphicFieldParsingTests: XCTestCase {
    func test_unknownTypeDoesNotThrow() throws {
        let json = """
        {"id":"x","order":1,"type":"COLOR_PICKER","label":"Color","required":true}
        """
        XCTAssertNoThrow(try JSONDecoder().decode(AnyFieldDTO.self, from: Data(json.utf8)))
    }

    func test_unknownTypeMapsToUnknownDTO() throws {
        let json = """
        {"id":"x","order":6,"type":"COLOR_PICKER","label":"Color","required":true}
        """
        let wrapper = try JSONDecoder().decode(AnyFieldDTO.self, from: Data(json.utf8))
        guard case .unknown(let dto) = wrapper.field else {
            return XCTFail("Expected unknown field")
        }
        XCTAssertEqual(dto.type, "COLOR_PICKER")
    }

    func test_missingRequiredFieldsDoNotCrash() throws {
        let json = """
        {"id":"x","order":1,"type":"TOGGLE"}
        """
        XCTAssertNoThrow(try JSONDecoder().decode(AnyFieldDTO.self, from: Data(json.utf8)))
    }

    func test_dropdownDefaultsAllowMultipleToFalse() throws {
        let json = """
        {"id":"billing","order":1,"type":"DROPDOWN","label":"Billing","options":[]}
        """
        let wrapper = try JSONDecoder().decode(AnyFieldDTO.self, from: Data(json.utf8))
        guard case .dropdown(let dto) = wrapper.field else {
            return XCTFail("Expected dropdown")
        }
        XCTAssertFalse(dto.allowMultiple)
        XCTAssertTrue(dto.options.isEmpty)
    }
}
