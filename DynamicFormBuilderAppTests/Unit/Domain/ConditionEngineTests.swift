import XCTest
@testable import DynamicFormBuilderApp

final class ConditionEngineTests: XCTestCase {
    private let engine = ConditionEngine()

    func test_showCondition_whenToggleOff_hidesField() {
        let field = FormField.checkbox(CheckboxFieldModel(
            id: "promo_tags",
            order: 7,
            label: "Tags",
            options: [],
            defaultValues: nil,
            metadata: nil,
            clickableTextColor: nil,
            validationRules: [],
            condition: FieldCondition(
                fieldId: "enable_ai_opt",
                op: .equals,
                expectedValue: .bool(true),
                action: .show
            )
        ))

        let visibility = engine.evaluateVisibility(
            fields: [field],
            states: ["enable_ai_opt": FieldState(value: .bool(false))]
        )

        XCTAssertEqual(visibility["promo_tags"], false)
    }

    func test_showCondition_whenToggleOn_showsField() {
        let field = FormField.checkbox(CheckboxFieldModel(
            id: "promo_tags",
            order: 7,
            label: "Tags",
            options: [],
            defaultValues: nil,
            metadata: nil,
            clickableTextColor: nil,
            validationRules: [],
            condition: FieldCondition(
                fieldId: "enable_ai_opt",
                op: .equals,
                expectedValue: .bool(true),
                action: .show
            )
        ))

        let visibility = engine.evaluateVisibility(
            fields: [field],
            states: ["enable_ai_opt": FieldState(value: .bool(true))]
        )

        XCTAssertEqual(visibility["promo_tags"], true)
    }
}
