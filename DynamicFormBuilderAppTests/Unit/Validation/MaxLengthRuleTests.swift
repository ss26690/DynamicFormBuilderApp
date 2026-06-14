import XCTest
@testable import DynamicFormBuilderApp

final class MaxLengthRuleTests: XCTestCase {
    func test_maxLengthRule_atLimit_passes() {
        let rule = MaxLengthRule(maxLength: 5, errorMessage: "Too long")
        XCTAssertTrue(rule.validate(.text("hello")))
    }

    func test_maxLengthRule_overLimit_fails() {
        let rule = MaxLengthRule(maxLength: 5, errorMessage: "Too long")
        XCTAssertFalse(rule.validate(.text("hello!")))
    }

    func test_maxLengthRule_nonText_passes() {
        let rule = MaxLengthRule(maxLength: 5, errorMessage: "Too long")
        XCTAssertTrue(rule.validate(.bool(true)))
    }
}
