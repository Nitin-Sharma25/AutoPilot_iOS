
//
//  AutoPilotApp.swift
//  AutoPilot
//

import SwiftUI
import FirebaseCore
import FirebaseAuth
import GoogleSignIn

@main
struct AutoPilotApp: App {

    @StateObject private var store = VehicleStore()

    @AppStorage("darkMode")
    private var darkMode = false

    // MARK: - Authentication States

    @State private var isAuthenticated = false
    @State private var authReady = false
    @State private var showLaunchScreen = true

    @State private var authenticatedUID: String?

    @State private var authListener:
        AuthStateDidChangeListenerHandle?

    // MARK: - Firebase Initialization

    init() {

        FirebaseApp.configure()
    }

    // MARK: - App Entry Point

    var body: some Scene {

        WindowGroup {

            Group {

                if showLaunchScreen || !authReady {

                    LaunchScreenView()

                } else if isAuthenticated {

                    HomeView()
                        .id(authenticatedUID)

                } else {

                    LoginView()
                }
            }
            .environmentObject(store)

            .preferredColorScheme(
                darkMode ? .dark : .light
            )

            // MARK: - Google Callback

            .onOpenURL { url in

                GIDSignIn.sharedInstance.handle(url)
            }

            // MARK: - Startup

            .task {

                store.start()

                startAuthenticationListener()

                if showLaunchScreen {

                    do {

                        try await Task.sleep(
                            nanoseconds: 2_000_000_000
                        )

                        withAnimation(.easeInOut(duration: 0.3)) {

                            showLaunchScreen = false
                        }

                    } catch {

                        // Startup task was cancelled.
                    }
                }
            }
        }
    }

    // MARK: - Authentication Monitoring

    @MainActor
    private func startAuthenticationListener() {

        guard authListener == nil else {
            return
        }

        authListener = Auth.auth()
            .addStateDidChangeListener { _, _ in

                DispatchQueue.main.async {

                    let user = Auth.auth().currentUser

                    authenticatedUID = user?.uid

                    isAuthenticated = user != nil

                    authReady = true
                }
            }
    }
}
