import SwiftUI

struct FieldLabel: View {
    @Environment(\.appTheme) private var theme
    let text: String
    let required: Bool

    var body: some View {
        HStack(spacing: 4) {
            Text(text)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(theme.textColor)
            if required {
                Text("*")
                    .foregroundStyle(theme.errorColor)
            }
        }
    }
}
