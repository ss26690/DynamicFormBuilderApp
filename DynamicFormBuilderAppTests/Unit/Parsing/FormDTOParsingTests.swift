import XCTest
@testable import DynamicFormBuilderApp

final class FormDTOParsingTests: XCTestCase {
    func test_parsesFormResponse() throws {
        let json = try TestFixtures.basePayloadJSON
        let dto = try JSONDecoder().decode(FormResponseDTO.self, from: Data(json.utf8))
        XCTAssertEqual(dto.formTitle, "Campaign Setup")
        XCTAssertEqual(dto.theme.backgroundColor, "#FFFFFF")
        XCTAssertEqual(dto.fields.count, 4)
    }

    func test_parsesTextFieldWithSubtype() throws {
        let json = """
        {"id":"name","order":1,"type":"TEXT","subtype":"PLAIN","label":"Name","required":true}
        """
        let wrapper = try JSONDecoder().decode(AnyFieldDTO.self, from: Data(json.utf8))
        guard case .text(let dto) = wrapper.field else {
            return XCTFail("Expected text field")
        }
        XCTAssertEqual(dto.id, "name")
        XCTAssertEqual(dto.subtype, "PLAIN")
        XCTAssertTrue(dto.required)
    }
}
