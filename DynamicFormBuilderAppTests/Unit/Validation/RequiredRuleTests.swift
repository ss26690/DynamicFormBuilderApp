import XCTest
@testable import DynamicFormBuilderApp

final class RequiredRuleTests: XCTestCase {
    func test_requiredRule_emptyString_fails() {
        let rule = RequiredRule(errorMessage: "Required")
        XCTAssertFalse(rule.validate(.text("")))
    }

    func test_requiredRule_whitespaceOnly_fails() {
        let rule = RequiredRule(errorMessage: "Required")
        XCTAssertFalse(rule.validate(.text("   ")))
    }

    func test_requiredRule_nonEmpty_passes() {
        let rule = RequiredRule(errorMessage: "Required")
        XCTAssertTrue(rule.validate(.text("hello")))
    }

    func test_requiredRule_emptyMultiSelection_fails() {
        let rule = RequiredRule(errorMessage: "Required")
        XCTAssertFalse(rule.validate(.multiSelection([])))
    }
}
