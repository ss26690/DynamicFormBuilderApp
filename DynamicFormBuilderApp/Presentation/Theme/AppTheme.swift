import Combine
import SwiftUI

final class AppTheme: ObservableObject {
    let backgroundColor: Color
    let textColor: Color
    let borderColor: Color
    let errorColor: Color
    let accentColor: Color

    static let defaultTheme = AppTheme(
        backgroundColor: Color(hex: "#FFFFFF"),
        textColor: Color(hex: "#111827"),
        borderColor: Color(hex: "#D1D5DB"),
        errorColor: Color(hex: "#B91C1C"),
        accentColor: Color(hex: "#2563EB")
    )

    init(
        backgroundColor: Color,
        textColor: Color,
        borderColor: Color,
        errorColor: Color,
        accentColor: Color
    ) {
        self.backgroundColor = backgroundColor
        self.textColor = textColor
        self.borderColor = borderColor
        self.errorColor = errorColor
        self.accentColor = accentColor
    }

    init(formTheme: FormTheme) {
        self.backgroundColor = Color(hex: formTheme.backgroundColor)
        self.textColor = Color(hex: formTheme.textColor)
        self.borderColor = Color(hex: formTheme.borderColor)
        self.errorColor = Color(hex: formTheme.errorColor)
        self.accentColor = Color(hex: formTheme.accentColor)
    }
}

private struct AppThemeKey: EnvironmentKey {
    static let defaultValue = AppTheme.defaultTheme
}

extension EnvironmentValues {
    var appTheme: AppTheme {
        get { self[AppThemeKey.self] }
        set { self[AppThemeKey.self] = newValue }
    }
}
