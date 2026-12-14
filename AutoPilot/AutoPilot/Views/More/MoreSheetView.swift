
//
//  MoreSheetView.swift
//  AutoPilot
//

import SwiftUI
import FirebaseAuth
import GoogleSignIn

struct MoreSheetView: View {

    @Binding var showMore: Bool

    @State private var showLogoutConfirmation = false
    @State private var showLogoutError = false
    @State private var logoutError = ""

    var body: some View {

        NavigationStack {

            ZStack {

                backgroundBubbles()

                ScrollView(showsIndicators: false) {

                    VStack(spacing: 16) {

                        Capsule()
                            .fill(.gray.opacity(0.35))
                            .frame(width: 45, height: 5)
                            .padding(.top, 8)

                        // MARK: - Header

                        HStack {

                            Text("More")
                                .font(.title2.bold())

                            Spacer()

                            Button {

                                withAnimation(.spring()) {
                                    showMore = false
                                }

                            } label: {

                                Image(systemName: "xmark")
                                    .font(.headline)
                                    .frame(width: 40, height: 40)
                                    .background(.ultraThinMaterial)
                                    .clipShape(Circle())
                            }
                        }

                        // MARK: - Profile Card

                        ProfileCardView()

                        // MARK: - Profile

                        NavigationLink {

                            ProfileView()

                        } label: {

                            MoreRowView(
                                icon: "person",
                                iconColor: .blue,
                                title: "Profile",
                                subtitle: "Manage your profile information"
                            )
                        }
                        .buttonStyle(.plain)

                        // MARK: - Settings

                        NavigationLink {

                            SettingsView()

                        } label: {

                            MoreRowView(
                                icon: "gearshape",
                                iconColor: .blue,
                                title: "Settings",
                                subtitle: "App preferences and configurations"
                            )
                        }
                        .buttonStyle(.plain)

                        // MARK: - Help & Support

                        NavigationLink {

                            HelpSupportView()

                        } label: {

                            MoreRowView(
                                icon: "questionmark.circle",
                                iconColor: .blue,
                                title: "Help & Support",
                                subtitle: "FAQs, guides and contact support"
                            )
                        }
                        .buttonStyle(.plain)

                        // MARK: - About

                        NavigationLink {

                            AboutAutoPilotView()

                        } label: {

                            MoreRowView(
                                icon: "info.circle",
                                iconColor: .blue,
                                title: "About AutoPilot",
                                subtitle: "App version and information"
                            )
                        }
                        .buttonStyle(.plain)

                        // MARK: - Logout

                        Button {

                            showLogoutConfirmation = true

                        } label: {

                            MoreRowView(
                                icon: "rectangle.portrait.and.arrow.right",
                                iconColor: .red,
                                title: "Logout",
                                subtitle: "Return to login screen"
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding()
                }
            }
            .toolbar(.hidden, for: .navigationBar)

            // MARK: - Logout Confirmation

            .confirmationDialog(
                "Logout from AutoPilot?",
                isPresented: $showLogoutConfirmation,
                titleVisibility: .visible
            ) {

                Button("Logout", role: .destructive) {
                    logout()
                }

                Button("Cancel", role: .cancel) {}

            } message: {

                Text("You can sign in again to access your garage.")
            }

            // MARK: - Logout Error

            .alert(
                "Logout Failed",
                isPresented: $showLogoutError
            ) {

                Button("OK", role: .cancel) {}

            } message: {

                Text(logoutError)
            }
        }
    }

    // MARK: - Firebase Logout

    private func logout() {

        do {

            // Sign out from Firebase

            try Auth.auth().signOut()

            // Sign out from Google

            GIDSignIn.sharedInstance.signOut()

            // Clear local profile cache

            UserDefaults.standard.removeObject(
                forKey: "autopilot.profile.name"
            )

            UserDefaults.standard.removeObject(
                forKey: "autopilot.profile.email"
            )

            // Close More Sheet

            showMore = false

        } catch {

            logoutError = error.localizedDescription
            showLogoutError = true
        }
    }
}

// MARK: - Header

struct HeaderView: View {

    let title: String
    let dismiss: DismissAction

    var body: some View {

        HStack {

            Button {

                dismiss()

            } label: {

                Image(systemName: "chevron.left")
                    .font(.headline)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }

            Spacer()

            Text(title)
                .font(.title2.bold())

            Spacer()

            Color.clear
                .frame(width: 44, height: 44)
        }
    }
}

// MARK: - Input Field

struct InputField: View {

    let title: String
    let icon: String

    @Binding var text: String

    var body: some View {

        HStack(spacing: 12) {

            Image(systemName: icon)
                .foregroundStyle(.blue)

            TextField(title, text: $text)
        }
        .padding()
        .background(.white.opacity(0.25))
        .clipShape(
            RoundedRectangle(cornerRadius: 15)
        )
    }
}

// MARK: - Preview

#Preview {

    MoreSheetView(showMore: .constant(true))
        .environmentObject(VehicleStore())
        .padding(11)
}
