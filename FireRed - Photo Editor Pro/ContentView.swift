//
//  ContentView.swift
//  FireRed - Photo Editor Pro
//

import SwiftUI

enum Sheet: Identifiable {
    case compose(AITool?)
    case editor(AITool?)
    case paywall
    case rewards
    case adPlayer
    case notifications
    case settings

    var id: String {
        switch self {
        case .compose(let t): return "compose-\(t?.id.uuidString ?? "blank")"
        case .editor(let t): return "editor-\(t?.id.uuidString ?? "blank")"
        case .paywall: return "paywall"
        case .rewards: return "rewards"
        case .adPlayer: return "ad"
        case .notifications: return "notif"
        case .settings: return "settings"
        }
    }
}

struct ContentView: View {
    @StateObject private var app = AppState()
    @State private var sheet: Sheet?
    @State private var showSplash: Bool = true

    var body: some View {
        ZStack {
            rootContent
                .environmentObject(app)
                .fullScreenCover(item: $sheet) { item in sheetView(item) }

            if showSplash {
                SplashScreen()
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .task {
            // Brief brand moment on launch — gives the assets a chance to settle
            // and the user a clear "FireRed" identity before the first real screen.
            try? await Task.sleep(nanoseconds: 1_400_000_000)
            withAnimation(.easeOut(duration: 0.35)) {
                showSplash = false
            }
        }
    }

    @ViewBuilder
    private var rootContent: some View {
        switch app.route {
        case .onboarding: OnboardingScreen()
        case .login:      LoginScreen()
        case .main:       mainShell
        }
    }

    private var mainShell: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch app.selectedTab {
                case .home:
                    HomeScreen(
                        onToolTap: { tool in
                            if tool.cost > 0, app.credits == 0 {
                                sheet = .paywall
                            } else {
                                sheet = .compose(tool)
                            }
                        },
                        onOpenRewards: { sheet = .rewards },
                        onOpenPaywall: { sheet = .paywall },
                        onOpenNotifications: { sheet = .notifications },
                        onOpenGallery: { app.selectedTab = .gallery }
                    )
                case .gallery:
                    GalleryScreen()
                case .rewards:
                    RewardsScreen(
                        onWatchAd: { sheet = .adPlayer },
                        onBuyCredits: { sheet = .paywall }
                    )
                case .profile:
                    ProfileScreen(
                        onOpenSettings: { sheet = .settings },
                        onOpenPaywall: { sheet = .paywall },
                        onOpenRewards: { sheet = .rewards },
                        onOpenGallery: { app.selectedTab = .gallery },
                        onOpenNotifications: { sheet = .notifications }
                    )
                case .create:
                    HomeScreen()
                }
            }
            .frame(maxHeight: .infinity)

            FRTabBar(active: $app.selectedTab) {
                sheet = .compose(nil)
            }
        }
        .ignoresSafeArea(.keyboard)
    }

    @ViewBuilder
    private func sheetView(_ item: Sheet) -> some View {
        switch item {
        case .compose:
            PromptComposerScreen(onClose: { sheet = nil })
                .environmentObject(app)
        case .editor(let tool):
            EditorScreen(initialTool: tool, onClose: { sheet = nil })
                .environmentObject(app)
        case .paywall:
            PaywallScreen(onClose: { sheet = nil })
                .environmentObject(app)
        case .rewards:
            RewardsScreen(
                onBack: { sheet = nil },
                onWatchAd: { sheet = .adPlayer },
                onBuyCredits: { sheet = .paywall }
            )
            .environmentObject(app)
        case .adPlayer:
            AdPlayerScreen(onComplete: { sheet = nil }, onClose: { sheet = nil })
                .environmentObject(app)
        case .notifications:
            NotificationsScreen(onBack: { sheet = nil })
                .environmentObject(app)
        case .settings:
            SettingsScreen(onBack: { sheet = nil })
                .environmentObject(app)
        }
    }
}

#Preview { ContentView() }
