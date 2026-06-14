import SwiftUI

struct CharacterCounter: View {
    @Environment(\.appTheme) private var theme
    let current: Int
    let max: Int

    var body: some View {
        Text("\(current)/\(max)")
            .font(.caption)
            .foregroundStyle(current >= max ? theme.errorColor : theme.textColor.opacity(0.7))
            .frame(maxWidth: .infinity, alignment: .trailing)
    }
}
