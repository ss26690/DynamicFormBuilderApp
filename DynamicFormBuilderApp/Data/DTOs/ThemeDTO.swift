import Foundation

struct ThemeDTO: Decodable, Equatable {
    static let defaultAccentColor = "#2563EB"

    let backgroundColor: String
    let textColor: String
    let borderColor: String
    let errorColor: String
    let accentColor: String

    enum CodingKeys: String, CodingKey {
        case backgroundColor = "background_color"
        case textColor = "text_color"
        case borderColor = "border_color"
        case errorColor = "error_color"
        case accentColor = "accent_color"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        backgroundColor = try container.decode(String.self, forKey: .backgroundColor)
        textColor = try container.decode(String.self, forKey: .textColor)
        borderColor = try container.decode(String.self, forKey: .borderColor)
        errorColor = try container.decode(String.self, forKey: .errorColor)
        accentColor = try container.decodeIfPresent(String.self, forKey: .accentColor) ?? Self.defaultAccentColor
    }
}
