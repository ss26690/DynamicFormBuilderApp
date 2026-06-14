import XCTest
@testable import DynamicFormBuilderApp

final class ValidationEngineTests: XCTestCase {
    private let engine = ValidationEngine()

    func test_validate_returnsFirstError() {
        let rules = [
            AnyValidationRule(RequiredRule(errorMessage: "Required")),
            AnyValidationRule(MaxLengthRule(maxLength: 3, errorMessage: "Too long"))
        ]
        XCTAssertEqual(engine.validate(value: .text(""), rules: rules), "Required")
    }

    func test_validateAll_collectsErrors() {
        let field = FormField.text(TextFieldModel(
            id: "name",
            order: 1,
            subtype: .plain,
            label: "Name",
            placeholder: nil,
            supportingText: nil,
            maxLength: nil,
            defaultValue: nil,
            validationRules: [AnyValidationRule(RequiredRule(errorMessage: "Required"))],
            condition: nil
        ))
        let errors = engine.validateAll(
            states: ["name": FieldState(value: .text(""))],
            fields: [field]
        )
        XCTAssertEqual(errors["name"], "Required")
    }
}
