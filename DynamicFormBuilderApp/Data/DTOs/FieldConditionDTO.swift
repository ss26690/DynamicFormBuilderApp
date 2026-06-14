import Foundation

struct FieldConditionDTO: Decodable, Equatable {
    let fieldId: String
    let op: String
    let value: ConditionValueDTO
    let action: String

    enum CodingKeys: String, CodingKey {
        case fieldId = "field_id"
        case op = "operator"
        case value
        case action
    }
}

enum ConditionValueDTO: Decodable, Equatable {
    case string(String)
    case bool(Bool)
    case int(Int)
    case double(Double)

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let boolValue = try? container.decode(Bool.self) {
            self = .bool(boolValue)
        } else if let intValue = try? container.decode(Int.self) {
            self = .int(intValue)
        } else if let doubleValue = try? container.decode(Double.self) {
            self = .double(doubleValue)
        } else {
            self = .string(try container.decode(String.self))
        }
    }
}
