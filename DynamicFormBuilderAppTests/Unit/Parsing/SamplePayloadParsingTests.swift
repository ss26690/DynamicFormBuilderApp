import XCTest
@testable import DynamicFormBuilderApp

final class SamplePayloadParsingTests: XCTestCase {
    func test_sampleCampaignJSON_parsesWithoutAccentColor() throws {
        let json = """
        {
          "theme": {
            "background_color": "#FFFFFF",
            "text_color": "#111827",
            "border_color": "#D1D5DB",
            "error_color": "#B91C1C"
          },
          "form_title": "Campaign Setup",
          "fields": [
            {
              "id": "campaign_name",
              "order": 1,
              "type": "TEXT",
              "subtype": "PLAIN",
              "label": "Campaign Name",
              "required": true
            },
            {
              "id": "accept_legal",
              "order": 4,
              "type": "CHECKBOX",
              "label": "I agree to the Terms of Service.",
              "required": true,
              "metadata": {
                "Terms of Service": "https://example.com/terms"
              },
              "clickable_text_color": "#2563EB"
            }
          ]
        }
        """
        let dto = try JSONDecoder().decode(FormResponseDTO.self, from: Data(json.utf8))
        XCTAssertEqual(dto.theme.accentColor, ThemeDTO.defaultAccentColor)
        XCTAssertEqual(dto.fields.count, 2)

        let definition = FormDTOMapper.map(dto)
        XCTAssertEqual(definition.title, "Campaign Setup")
        XCTAssertEqual(definition.fields.count, 2)
    }

    func test_bundleFormJSON_loadsSuccessfully() async throws {
        let provider = LocalJSONFormDataProvider(bundle: .main)
        let repo = LocalFormRepository(provider: provider)
        let definition = try await repo.fetchFormDefinition()
        XCTAssertEqual(definition.title, "Campaign Setup")
        XCTAssertEqual(definition.fields.count, 4)
    }
}
