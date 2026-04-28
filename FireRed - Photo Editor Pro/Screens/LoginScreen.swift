import SwiftUI

struct LoginScreen: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        ZStack {
            FR.Color.bg.ignoresSafeArea()

            Circle()
                .fill(
                    RadialGradient(colors: [
                        Color(red: 1.0, green: 0.706, blue: 0.353).opacity(0.45),
                        FR.Color.flame500.opacity(0)
                    ], center: .center, startRadius: 30, endRadius: 220)
                )
                .frame(width: 420, height: 420)
                .offset(y: -240)

            VStack(spacing: 0) {
                logoSection
                    .padding(.top, 70)

                Spacer()

                actions
            }
        }
    }

    private var logoSection: some View {
        VStack(spacing: 18) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(FR.Gradient.flame)
                Image(systemName: "flame.fill")
                    .font(.system(size: 42, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 76, height: 76)
            .frFlameShadow()

            Text("Hoş geldin")
                .font(FR.Font.h1)
                .foregroundStyle(FR.Color.ink)
                .multilineTextAlignment(.center)

            (Text("Hesap açmadan başla. ").foregroundStyle(FR.Color.ink2) +
             Text("2 ücretsiz kredi").foregroundStyle(FR.Color.flame600).fontWeight(.bold) +
             Text(" hediye!").foregroundStyle(FR.Color.ink2))
                .font(FR.Font.bodySm)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 280)
        }
    }

    private var actions: some View {
        VStack(spacing: 14) {
            FRPrimaryButton(title: "Kullanmaya başla", icon: "arrow.right") {
                app.signInAsGuest()
            }

            VStack(spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: "icloud")
                        .font(.system(size: 11, weight: .medium))
                    Text("Verilerini korumak için iPhone iCloud yedeklemesini kullanabilirsin")
                        .font(FR.Font.text(11))
                }
                .foregroundStyle(FR.Color.ink3)
                .multilineTextAlignment(.center)

                (Text("Devam ederek ").foregroundStyle(FR.Color.ink3) +
                 Text("Kullanım Şartları").foregroundStyle(FR.Color.ink).underline() +
                 Text(" ve ").foregroundStyle(FR.Color.ink3) +
                 Text("Gizlilik Politikası").foregroundStyle(FR.Color.ink).underline() +
                 Text("'nı kabul ediyorsun.").foregroundStyle(FR.Color.ink3))
                    .font(FR.Font.text(11))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .padding(.horizontal, 8)
                    .padding(.top, 4)
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 36)
    }
}
