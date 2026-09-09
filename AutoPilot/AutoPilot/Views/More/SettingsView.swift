//
//  SettingsView.swift
//  AutoPilot
//
//  Created by Nitin on 09/09/26.
//

import SwiftUI

struct SettingsView: View {

    @Environment(\.dismiss) private var dismiss

    @AppStorage("notificationsEnabled")
    private var notificationsEnabled = true

    @AppStorage("darkMode")
    private var darkMode = false

    var body: some View {

        ZStack {

            backgroundBubbles()

            ScrollView {

                VStack(spacing: 20) {

                    HeaderView(
                        title: "Settings",
                        dismiss: dismiss
                    )

                  

                        VStack(spacing: 0) {

                            SettingsToggleRow(
                                icon: "bell.fill",
                                title: "Notifications",
                                isOn: $notificationsEnabled
                            )

                            Divider()

                            SettingsToggleRow(
                                icon: "moon.fill",
                                title: "Dark Mode",
                                isOn: $darkMode
                            )
                        }.glassCard()
                    

                   

                        VStack(spacing: 0) {

                            SettingsNavigationRow(
                                icon: "lock.fill",
                                title: "Privacy & Security"
                            )

                            Divider()

                            SettingsNavigationRow(
                                icon: "arrow.clockwise.icloud.fill",
                                title: "Backup & Sync"
                            )

                            Divider()

                            SettingsNavigationRow(
                                icon: "globe",
                                title: "Language"
                            )
                        }.glassCard()
                    

                    

                        VStack(spacing: 0) {

                            SettingsNavigationRow(
                                icon: "questionmark.circle.fill",
                                title: "Help & Support"
                            )

                            Divider()

                            SettingsNavigationRow(
                                icon: "info.circle.fill",
                                title: "About AutoPilot"
                            )
                        }.glassCard()
                    }
                
                .padding()
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: Toggle Row

struct SettingsToggleRow: View {

    let icon: String
    let title: String
    @Binding var isOn: Bool

    var body: some View {

        HStack {

            Image(systemName: icon)
                .foregroundStyle(.blue)
                .frame(width: 30)

            Text(title)

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
        }
        .padding(.vertical, 14)
    }
}

// MARK: Navigation Row

struct SettingsNavigationRow: View {

    let icon: String
    let title: String

    var body: some View {

        HStack {

            Image(systemName: icon)
                .foregroundStyle(.blue)
                .frame(width: 30)

            Text(title)

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 15)
    }
}
