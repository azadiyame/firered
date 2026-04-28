import SwiftUI

// MARK: - Buttons

struct FRPrimaryButton: View {
    let title: String
    var icon: String? = nil
    var height: CGFloat = 52
    var fontSize: CGFloat = 16
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon { Image(systemName: icon).font(.system(size: fontSize - 2, weight: .semibold)) }
                Text(title)
                    .font(FR.Font.display(fontSize, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .foregroundStyle(.white)
            .background(FR.Gradient.flame)
            .clipShape(Capsule())
            .frFlameShadow()
        }
        .buttonStyle(FRPressStyle())
    }
}

struct FRGhostButton: View {
    let title: String
    var icon: String? = nil
    var systemSymbol: String? = nil
    var height: CGFloat = 52
    var background: Color = .white
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemSymbol {
                    Image(systemName: systemSymbol).font(.system(size: 14, weight: .semibold))
                }
                Text(title)
                    .font(FR.Font.display(16, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .foregroundStyle(FR.Color.ink)
            .background(background)
            .overlay(Capsule().stroke(FR.Color.line2, lineWidth: 1))
            .clipShape(Capsule())
        }
        .buttonStyle(FRPressStyle())
    }
}

struct FRDarkButton: View {
    let title: String
    var icon: AnyView? = nil
    var height: CGFloat = 52
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon { icon }
                Text(title).font(FR.Font.display(16, weight: .semibold))
            }
            .frame(maxWidth: .infinity).frame(height: height)
            .foregroundStyle(.white)
            .background(FR.Color.ink)
            .clipShape(Capsule())
            .shadow(color: FR.Color.ink.opacity(0.18), radius: 7, x: 0, y: 6)
        }
        .buttonStyle(FRPressStyle())
    }
}

struct FRPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Logo & FireCoin

struct FRLogo: View {
    var size: CGFloat = 28
    var iconSize: CGFloat = 16
    var fontSize: CGFloat = 18

    var body: some View {
        HStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: size * 0.3, style: .continuous)
                    .fill(FR.Gradient.flame)
                Image(systemName: "flame.fill")
                    .font(.system(size: iconSize, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: size, height: size)
            .frFlameShadow()

            HStack(spacing: 0) {
                Text("FireRed").font(FR.Font.display(fontSize, weight: .bold))
                    .foregroundStyle(FR.Color.ink)
                Text(".").font(FR.Font.display(fontSize, weight: .bold))
                    .foregroundStyle(FR.Color.flame500)
            }
            .tracking(-0.5)
        }
    }
}

struct FireCoin: View {
    var size: CGFloat = 22

    var body: some View {
        ZStack {
            Circle().fill(FR.Gradient.coin)
            Circle()
                .stroke(Color.white.opacity(0.5), lineWidth: max(0.6, size * 0.04))
                .padding(size * 0.12)
            Image(systemName: "flame.fill")
                .font(.system(size: size * 0.55, weight: .bold))
                .foregroundStyle(.white.opacity(0.95))
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Photo placeholder

struct FRPhoto: View {
    var hue: Double = 22
    var sat: Double = 60
    var light: Double = 65
    var label: String? = nil

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            LinearGradient(
                colors: [
                    Color(hue: hue / 360, saturation: sat / 100, brightness: light / 100),
                    Color(hue: (hue + 20) / 360, saturation: max(0, sat - 10) / 100, brightness: max(0, light - 15) / 100)
                ],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )

            if let label {
                Text(label.uppercased())
                    .font(FR.Font.mono(9, weight: .medium))
                    .tracking(0.5)
                    .foregroundStyle(.white.opacity(0.7))
                    .padding(8)
            }
        }
    }
}

// MARK: - Cards

struct FRCard<Content: View>: View {
    var padding: CGFloat = 18
    var corner: CGFloat = FR.Radius.lg
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .background(FR.Color.surface)
            .overlay(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .stroke(FR.Color.line, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
    }
}

// MARK: - Credit pill

struct FRCreditPill: View {
    let credits: Int
    var showPlus: Bool = true
    var onPlus: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 4) {
            FireCoin(size: 22)
            Text("\(credits)")
                .font(FR.Font.mono(15, weight: .semibold))
                .foregroundStyle(FR.Color.flame700)
                .padding(.leading, 2)

            if showPlus {
                Button { onPlus?() } label: {
                    ZStack {
                        Circle().fill(FR.Color.flame500)
                        Image(systemName: "plus")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 20, height: 20)
                }
                .padding(.leading, 2)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .frame(height: 36)
        .background(FR.Color.flame50)
        .overlay(Capsule().stroke(FR.Color.flame100, lineWidth: 1))
        .clipShape(Capsule())
    }
}

// MARK: - Round icon button

struct FRRoundIconButton: View {
    let symbol: String
    var size: CGFloat = 36
    var iconSize: CGFloat = 18
    var dot: Bool = false
    var foreground: Color = FR.Color.ink2
    var background: Color = .white
    var border: Color? = FR.Color.line
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                ZStack {
                    Image(systemName: symbol)
                        .font(.system(size: iconSize, weight: .medium))
                        .foregroundStyle(foreground)
                }
                .frame(width: size, height: size)
                .background(background)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(border ?? .clear, lineWidth: border == nil ? 0 : 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                if dot {
                    Circle()
                        .fill(FR.Color.flame500)
                        .frame(width: 7, height: 7)
                        .overlay(Circle().stroke(.white, lineWidth: 2))
                        .offset(x: -7, y: 7)
                }
            }
            .frame(width: size, height: size)
        }
        .buttonStyle(FRPressStyle())
    }
}

// MARK: - Header

struct FRSectionHeader: View {
    let title: String
    var trailing: AnyView? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(FR.Font.h3).foregroundStyle(FR.Color.ink)
            Spacer()
            if let trailing { trailing }
        }
    }
}

struct FRCaption: View {
    let text: String
    var color: Color = FR.Color.ink3
    var body: some View {
        Text(text.uppercased())
            .font(FR.Font.text(11, weight: .semibold))
            .tracking(0.7)
            .foregroundStyle(color)
    }
}
