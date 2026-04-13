import SwiftUI

enum DSColors {
    // Brand – vivid, saturated, tuned for Liquid Glass
    static let primary      = Color(red: 0.18, green: 0.48, blue: 0.98)
    static let primaryLight = Color(red: 0.50, green: 0.74, blue: 1.00)
    static let accent       = Color(red: 0.38, green: 0.62, blue: 1.00)

    // Semantic
    static let success   = Color(red: 0.15, green: 0.73, blue: 0.55)
    static let warning   = Color(red: 1.00, green: 0.76, blue: 0.20)
    static let error     = Color(red: 0.98, green: 0.30, blue: 0.38)
    static let secondary = Color(red: 0.40, green: 0.58, blue: 0.78)

    // Background system – Liquid Glass sky gradient
    static let backgroundTop    = Color(red: 0.82, green: 0.93, blue: 1.00)
    static let backgroundMid    = Color(red: 0.72, green: 0.87, blue: 0.99)
    static let backgroundBottom = Color(red: 0.60, green: 0.80, blue: 0.97)
    static let background       = Color(red: 0.77, green: 0.90, blue: 0.99)

    // Glass surface layers
    static let surface         = Color.white.opacity(0.22)
    static let surfaceElevated = Color.white.opacity(0.38)
    static let stroke          = Color.white.opacity(0.55)
    static let shadow          = Color(red: 0.10, green: 0.22, blue: 0.65).opacity(0.14)

    // Glass-specific helpers
    static let glassHighlight  = Color.white
    static let glassShadow     = Color(red: 0.10, green: 0.22, blue: 0.65)

    // Text – optimised for glass / light surfaces
    static let onBackground = Color(red: 0.07, green: 0.13, blue: 0.28)
    static let onSurface    = Color(red: 0.09, green: 0.15, blue: 0.30)
    static let onSecondary  = Color(red: 0.27, green: 0.39, blue: 0.58)
    static let onTertiary   = Color(red: 0.43, green: 0.53, blue: 0.68)
}
