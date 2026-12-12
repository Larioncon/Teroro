//
//  NotificationPermissionView.swift
//  Teroro
//
//  Created by Chmil Oleksandr on 3/11/26.
//

import SwiftUI

struct NotificationPermissionView: View {
    let onClose: () -> Void
    let onOpenSettings: () -> Void
    @ObservedObject private var languageManager = LanguageManager.shared

    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture {
                    // Block tap gestures from passing through to background views
                }

            VStack(spacing: 16) {
                ZStack {
                    Text(languageManager.localizedString(forKey: "notification.permission.title"))
                        .font(.title3.weight(.semibold))
                        .frame(maxWidth: .infinity, alignment: .center)

                    HStack {
                        Spacer()
                        Button(action: onClose) {
                            Image(systemName: "xmark")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                                .padding(8)
                        }
                    }
                }

                Text(languageManager.localizedString(forKey: "notification.permission.message"))
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Button(action: onOpenSettings) {
                    Text(languageManager.localizedString(forKey: "notification.permission.open.settings"))
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.accentColor)
                        )
                        .foregroundStyle(.white)
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(Color.secondary.opacity(0.12))
            )
            .padding(24)
            .adaptiveContentWidth(max: 420)
            .contentShape(RoundedRectangle(cornerRadius: 20))
            .onTapGesture {
                // Consume taps on the modal card content so they don't trigger the background gesture
            }
        }
    }
}

#Preview {
    NotificationPermissionView(onClose: {}, onOpenSettings: {})
}
