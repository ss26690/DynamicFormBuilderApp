import Foundation

enum ConditionOperator: String, Equatable {
    case equals
    case notEquals = "not_equals"
    case unknown

    init(raw: String) {
        self = ConditionOperator(rawValue: raw) ?? .unknown
    }
}

enum ConditionAction: String, Equatable {
    case show
    case hide
    case enable
    case disable
    case unknown

    init(raw: String) {
        self = ConditionAction(rawValue: raw) ?? .unknown
    }
}

struct FieldCondition: Equatable {
    let fieldId: String
    let op: ConditionOperator
    let expectedValue: ConditionExpectedValue
    let action: ConditionAction
}

enum ConditionExpectedValue: Equatable {
    case string(String)
    case bool(Bool)
    case int(Int)
    case double(Double)

    init(dto: ConditionValueDTO) {
        switch dto {
        case .string(let value): self = .string(value)
        case .bool(let value): self = .bool(value)
        case .int(let value): self = .int(value)
        case .double(let value): self = .double(value)
        }
    }
}
