import SwiftUI

struct FieldError: View {
    @Environment(\.appTheme) private var theme
    let message: String

    var body: some View {
        Text(message)
            .font(.caption)
            .foregroundStyle(theme.errorColor)
    }
}
