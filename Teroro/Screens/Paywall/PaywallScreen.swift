import SwiftUI
import UIKit

struct PaywallScreen: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    @StateObject private var subscriptionService = SubscriptionService.shared
    @ObservedObject private var languageManager = LanguageManager.shared
    @State private var selectedPeriod: SubscriptionPlanPeriod = .week
    @State private var isTrialEnabled = false

    private var selectedProductID: String {
        selectedPeriod.productID(isTrialEnabled: isTrialEnabled)
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(.systemBackground),
                    Color.primaryColor.opacity(0.18),
                    Color(.secondarySystemBackground)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            DuoAdaptiveLayout { isDuo, _ in
                GeometryReader { proxy in
                    let isUnfoldedDuoPortrait = UIDevice.current.userInterfaceIdiom == .phone
                        && proxy.size.height > proxy.size.width
                        && proxy.size.width > 500

                    if isUnfoldedDuoPortrait {
                        paywallContent(isDuo: isDuo, isUnfoldedDuoPortrait: true)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ViewThatFits(in: .vertical) {
                            paywallContent(isDuo: isDuo, isUnfoldedDuoPortrait: false)
                            ScrollView(showsIndicators: false) {
                                paywallContent(isDuo: isDuo, isUnfoldedDuoPortrait: false)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
            }
        }
        .applyLegacyNavigation()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .task {
            await subscriptionService.bootstrap()
        }
        .alert("common.error", isPresented: Binding(get: {
            subscriptionService.errorMessage != nil
        }, set: { newValue in
            if !newValue {
                subscriptionService.clearError()
            }
        }), actions: {
            Button("common.ok") {
                subscriptionService.clearError()
            }
        }, message: {
            Text(subscriptionService.errorMessage ?? "")
        })
    }

    private func paywallContent(isDuo: Bool, isUnfoldedDuoPortrait: Bool) -> some View {
        VStack(spacing: isDuo ? 12 : 18) {
            topBar

            if !isDuo && !shouldCenterVertically {
                Spacer()
            }

            VStack(spacing: isDuo ? 12 : 18) {
                Image(systemName: "calendar.badge.clock")
                    .font(.system(size: isDuo ? 38 : 54, weight: .semibold))
                    .foregroundStyle(Color.primaryColor)
                    .frame(width: isDuo ? 84 : 116, height: isDuo ? 84 : 116)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(Circle().strokeBorder(Color.primaryColor.opacity(0.25), lineWidth: 1))
//                    .padding(.top, isSmallScreen ? 0 : 100)

                VStack(spacing: isDuo ? 4 : 8) {
                    Text(languageManager.localizedString(forKey: "paywall.unlock.pro"))
                        .font(.system(size: isDuo ? 28 : 32, weight: .bold))

                    Text(languageManager.localizedString(forKey: "paywall.subtitle"))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 18)
                }

                VStack(spacing: isDuo ? 8 : 10) {
                    ForEach(SubscriptionPlanPeriod.allCases) { period in
                        PlanOptionView(
                            period: period,
                            price: subscriptionService.localizedPrice(for: period.productID(isTrialEnabled: isTrialEnabled)),
                            isTrialEnabled: isTrialEnabled,
                            isSelected: selectedPeriod == period,
                            isCompact: isDuo
                        ) {
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                                selectedPeriod = period
                            }
                        }
                    }
                }
                .padding(.top, isDuo ? 0 : 4)
            }
            .frame(maxHeight: shouldCenterVertically ? .infinity : nil, alignment: .center)

            if isUnfoldedDuoPortrait {
                Spacer(minLength: 75)
            }

            TrialToggleView(isTrialEnabled: $isTrialEnabled, isCompact: isDuo)

            VStack(spacing: isDuo ? 8 : 12) {
                Button {
                    Task {
                        let didPurchase = await subscriptionService.purchase(productID: selectedProductID)
                        if didPurchase {
                            close()
                        }
                    }
                } label: {
                    HStack(spacing: 10) {
                        if subscriptionService.isPurchasing {
                            ProgressView()
                                .tint(.white)
                        }

                        Text(subscriptionService.isPurchasing ? languageManager.localizedString(forKey: "paywall.processing") : languageManager.localizedString(forKey: "paywall.continue"))
                            .font(.headline)
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: isDuo ? 48 : 54)
                    .background(subscriptionService.isPurchasing ? Color.secondary.opacity(0.35) : Color.primaryColor, in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(subscriptionService.isPurchasing)

                footerLinks
            }
            .padding(.top, isDuo ? 4 : 8)
        }
        .padding(.horizontal, 20)
        .padding(.top, isDuo ? 0 : adaptivePaddingTopPW)
        .padding(.bottom, 4)
        .adaptiveContentWidth(max: 480)
    }

    @ViewBuilder
    private var topBar: some View {
        if #unavailable(iOS 26.0) {
            HStack {
                Button {
                    close()
                } label: {
                    Image(systemName: "chevron.backward")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.primary)
                        .frame(width: 36, height: 36)
                        .background(.ultraThinMaterial, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(languageManager.localizedString(forKey: "paywall.close"))

                Spacer()
            }
        }
    }

    private var footerLinks: some View {
        HStack(spacing: 12) {
            Button("paywall.restore.button") {
                Task {
                    let didRestore = await subscriptionService.restore()
                    if didRestore {
                        close()
                    }
                }
            }

            Text("paywall.feature.bullet")
                .foregroundStyle(.secondary)

            Button("paywall.legal.terms") {
                open(AppConstants.termsOfUseLink)
            }

            Text("paywall.feature.bullet")
                .foregroundStyle(.secondary)

            Button("paywall.legal.privacy.policy") {
                open(AppConstants.privacyPolicyLink)
            }
        }
        .font(.caption.weight(.medium))
        .foregroundStyle(.secondary)
        .lineLimit(1)
        .minimumScaleFactor(0.75)
        .disabled(subscriptionService.isPurchasing)
    }

    private func open(_ string: String) {
        guard let url = URL(string: string) else { return }
        openURL(url)
    }

    private func close() {
//        appState.isShowPaywall = false
        dismiss()
    }
}

private extension View {
    @ViewBuilder
    func applyLegacyNavigation() -> some View {
        if #unavailable(iOS 26.0) {
            self
                .navigationBarBackButtonHidden(true)
                .swipeBackGestureEnabled()
        } else {
            self
        }
    }
}


private struct PlanOptionView: View {
    let period: SubscriptionPlanPeriod
    let price: String
    let isTrialEnabled: Bool
    let isSelected: Bool
    let isCompact: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(period.localizedTitle)
                        .font(.title3.weight(.bold))

                    Text(isTrialEnabled ? LanguageManager.shared.localizedString(forKey: "paywall.get.free.trial") : period.localizedProductTitle)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 8)

                Text(price)
                    .font(.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Color.primaryColor : .secondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, isCompact ? 10 : 16)
            .frame(maxWidth: .infinity, minHeight: isCompact ? 62 : 74)
            .background {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(isSelected ? Color.primaryColor.opacity(0.2) : Color(.systemBackground))
                    .animation(.easeInOut(duration: 0.2), value: isSelected)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(isSelected ? Color.primaryColor.opacity(0.7) : Color.secondary.opacity(0.16), lineWidth: 1.2)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct TrialToggleView: View {
    @Binding var isTrialEnabled: Bool
    let isCompact: Bool

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(isTrialEnabled ? LanguageManager.shared.localizedString(forKey: "paywall.free.trial.enabled") : LanguageManager.shared.localizedString(forKey: "paywall.free.trial.disabled"))
                    .font(.headline)
                Text(isTrialEnabled ? LanguageManager.shared.localizedString(forKey: "paywall.trial.includes.desc") : LanguageManager.shared.localizedString(forKey: "paywall.trial.starts.without.desc"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Toggle("", isOn: $isTrialEnabled.animation(.spring(response: 0.28, dampingFraction: 0.82)))
                .labelsHidden()
                .tint(.primaryColor)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, isCompact ? 10 : 16)
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.secondary.opacity(0.16), lineWidth: 1)
        }
    }
}

#Preview {
    PaywallScreen()
        .environmentObject(AppState())
}
