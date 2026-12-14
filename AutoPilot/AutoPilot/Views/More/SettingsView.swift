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

                            NavigationLink { SettingsInfoView(title: "Privacy & Security", detail: "Vehicle, expense, service and reminder records are stored locally on this device. Cloud sync and account authentication are not configured in this build.") } label: {
                                SettingsNavigationRow(icon: "lock.fill", title: "Privacy & Security")
                            }.buttonStyle(.plain)

                            Divider()

                            NavigationLink { SettingsInfoView(title: "Backup & Sync", detail: "Your records are saved locally on this device. Automatic cloud backup and cross-device sync are not enabled in this submission build.") } label: {
                                SettingsNavigationRow(icon: "arrow.clockwise.icloud.fill", title: "Backup & Sync")
                            }.buttonStyle(.plain)

                            Divider()

                            NavigationLink { SettingsInfoView(title: "Language", detail: "AutoPilot currently uses English. Additional language localization has not been implemented yet.") } label: {
                                SettingsNavigationRow(icon: "globe", title: "Language")
                            }.buttonStyle(.plain)
                        }.glassCard()
                    

                    

                        VStack(spacing: 0) {

                            NavigationLink { HelpSupportView() } label: {
                                SettingsNavigationRow(icon: "questionmark.circle.fill", title: "Help & Support")
                            }.buttonStyle(.plain)

                            Divider()

                            NavigationLink { AboutAutoPilotView() } label: {
                                SettingsNavigationRow(icon: "info.circle.fill", title: "About AutoPilot")
                            }.buttonStyle(.plain)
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


struct SettingsInfoView: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let detail: String
    var body: some View {
        ZStack {
            backgroundBubbles()
            VStack(alignment: .leading, spacing: 20) {
                HeaderView(title: title, dismiss: dismiss)
                Text(detail).font(.body).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading).padding().glassCard()
                Spacer()
            }.padding()
        }.navigationBarHidden(true)
    }
}
