import SwiftUI

enum FR {
    enum Color {
        static let flame50  = SwiftUI.Color(red: 1.00, green: 0.957, blue: 0.933)
        static let flame100 = SwiftUI.Color(red: 1.00, green: 0.898, blue: 0.827)
        static let flame200 = SwiftUI.Color(red: 1.00, green: 0.788, blue: 0.639)
        static let flame300 = SwiftUI.Color(red: 1.00, green: 0.651, blue: 0.427)
        static let flame400 = SwiftUI.Color(red: 1.00, green: 0.522, blue: 0.251)
        static let flame500 = SwiftUI.Color(red: 1.00, green: 0.353, blue: 0.122)
        static let flame600 = SwiftUI.Color(red: 0.910, green: 0.243, blue: 0.039)
        static let flame700 = SwiftUI.Color(red: 0.722, green: 0.180, blue: 0.027)
        static let flame800 = SwiftUI.Color(red: 0.510, green: 0.133, blue: 0.043)

        static let bg        = SwiftUI.Color(red: 0.984, green: 0.973, blue: 0.957)
        static let surface   = SwiftUI.Color.white
        static let surface2  = SwiftUI.Color(red: 0.961, green: 0.945, blue: 0.918)
        static let line      = SwiftUI.Color(red: 0.925, green: 0.902, blue: 0.863)
        static let line2     = SwiftUI.Color(red: 0.886, green: 0.859, blue: 0.816)

        static let ink   = SwiftUI.Color(red: 0.102, green: 0.086, blue: 0.071)
        static let ink2  = SwiftUI.Color(red: 0.290, green: 0.259, blue: 0.224)
        static let ink3  = SwiftUI.Color(red: 0.541, green: 0.506, blue: 0.459)
        static let ink4  = SwiftUI.Color(red: 0.722, green: 0.686, blue: 0.631)

        static let success = SwiftUI.Color(red: 0.122, green: 0.541, blue: 0.361)
        static let warn    = SwiftUI.Color(red: 0.780, green: 0.478, blue: 0.000)
        static let error   = SwiftUI.Color(red: 0.819, green: 0.263, blue: 0.263)
        static let info    = SwiftUI.Color(red: 0.146, green: 0.388, blue: 0.694)

        static let editorBg  = SwiftUI.Color(red: 0.055, green: 0.043, blue: 0.031)
        static let editorBg2 = SwiftUI.Color(red: 0.102, green: 0.078, blue: 0.063)
    }

    enum Gradient {
        static let flame = LinearGradient(
            colors: [
                SwiftUI.Color(red: 1.00, green: 0.478, blue: 0.176),
                SwiftUI.Color(red: 1.00, green: 0.353, blue: 0.122),
                SwiftUI.Color(red: 0.910, green: 0.243, blue: 0.039)
            ],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
        static let flameSoft = LinearGradient(
            colors: [Color.flame50, Color.bg],
            startPoint: .top, endPoint: .bottom
        )
        static let coin = LinearGradient(
            colors: [
                SwiftUI.Color(red: 1.00, green: 0.698, blue: 0.247),
                SwiftUI.Color(red: 1.00, green: 0.478, blue: 0.176),
                SwiftUI.Color(red: 0.910, green: 0.243, blue: 0.039)
            ],
            startPoint: .top, endPoint: .bottom
        )
    }

    enum Radius {
        static let xs:  CGFloat = 8
        static let sm:  CGFloat = 12
        static let md:  CGFloat = 16
        static let lg:  CGFloat = 22
        static let xl:  CGFloat = 28
        static let xxl: CGFloat = 36
        static let pill: CGFloat = 999
    }

    enum Font {
        static func display(_ size: CGFloat, weight: SwiftUI.Font.Weight = .bold) -> SwiftUI.Font {
            .system(size: size, weight: weight, design: .default)
        }
        static func text(_ size: CGFloat, weight: SwiftUI.Font.Weight = .regular) -> SwiftUI.Font {
            .system(size: size, weight: weight, design: .default)
        }
        static func mono(_ size: CGFloat, weight: SwiftUI.Font.Weight = .medium) -> SwiftUI.Font {
            .system(size: size, weight: weight, design: .monospaced)
        }

        static let h1 = display(34, weight: .bold)
        static let h2 = display(26, weight: .bold)
        static let h3 = display(20, weight: .bold)
        static let h4 = display(17, weight: .semibold)
        static let body    = text(15)
        static let bodySm  = text(13)
        static let caption = text(11, weight: .semibold)
    }

    enum Shadow {
        static func card<V: View>(_ view: V) -> some View {
            view.shadow(color: SwiftUI.Color.black.opacity(0.04), radius: 1, x: 0, y: 1)
                .shadow(color: SwiftUI.Color.black.opacity(0.06), radius: 12, x: 0, y: 8)
        }
        static func pop<V: View>(_ view: V) -> some View {
            view.shadow(color: SwiftUI.Color.black.opacity(0.08), radius: 6, x: 0, y: 4)
                .shadow(color: SwiftUI.Color.black.opacity(0.12), radius: 24, x: 0, y: 24)
        }
        static func flame<V: View>(_ view: V) -> some View {
            view.shadow(color: SwiftUI.Color(red: 1.00, green: 0.353, blue: 0.122).opacity(0.28), radius: 12, x: 0, y: 8)
                .shadow(color: SwiftUI.Color(red: 0.910, green: 0.243, blue: 0.039).opacity(0.18), radius: 3, x: 0, y: 2)
        }
    }
}

extension View {
    func frCardShadow() -> some View { FR.Shadow.card(self) }
    func frPopShadow() -> some View { FR.Shadow.pop(self) }
    func frFlameShadow() -> some View { FR.Shadow.flame(self) }
}
