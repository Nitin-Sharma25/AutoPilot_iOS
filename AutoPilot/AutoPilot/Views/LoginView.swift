
//
//  LoginView.swift
//  AutoPilot
//

import SwiftUI
import FirebaseCore
import FirebaseAuth
import GoogleSignIn
import UIKit

struct LoginView: View {

    // MARK: - States

    @State private var email = ""
    @State private var password = ""

    @State private var showMessage = false
    @State private var message = ""

    @State private var isLoading = false
    @State private var isGoogleLoading = false

    private var isBusy: Bool {
        isLoading || isGoogleLoading
    }

    // MARK: - Body

    var body: some View {

        NavigationStack {

            ZStack {

                backgroundBubbles()
                    .ignoresSafeArea()

                ScrollView {

                    VStack(spacing: 30) {

                        Spacer(minLength: 40)

                        // MARK: - Logo

                        VStack(spacing: 12) {

                            Image(systemName: "car.fill")
                                .font(.system(size: 34))
                                .foregroundStyle(.blue)

                            Text("AutoPilot")
                                .font(.system(
                                    size: 42,
                                    weight: .bold
                                ))

                            Text("Smart Vehicle Care")
                                .foregroundStyle(.secondary)
                        }

                        // MARK: - Login Card

                        VStack(alignment: .leading, spacing: 20) {

                            VStack(alignment: .leading, spacing: 6) {

                                Text("Welcome Back")
                                    .font(.title.bold())

                                Text("Sign in to continue")
                                    .foregroundStyle(.secondary)
                            }

                            // MARK: - Email

                            HStack {

                                Image(systemName: "envelope")
                                    .foregroundStyle(.secondary)

                                TextField(
                                    "Email Address",
                                    text: $email
                                )
                                .keyboardType(.emailAddress)
                                .textContentType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                            }
                            .padding()
                            .background(.white.opacity(0.7))
                            .clipShape(
                                RoundedRectangle(cornerRadius: 13)
                            )

                            // MARK: - Password

                            HStack {

                                Image(systemName: "lock")
                                    .foregroundStyle(.secondary)

                                SecureField(
                                    "Password",
                                    text: $password
                                )
                                .textContentType(.password)
                            }
                            .padding()
                            .background(.white.opacity(0.7))
                            .clipShape(
                                RoundedRectangle(cornerRadius: 13)
                            )

                            // MARK: - Forgot Password

                            HStack {

                                Spacer()

                                Button("Forgot Password?") {
                                    resetPassword()
                                }
                                .font(.footnote)
                                .disabled(isBusy)
                            }

                            // MARK: - Login Button

                            Button {

                                login()

                            } label: {

                                HStack {

                                    if isLoading {

                                        ProgressView()
                                            .tint(.white)
                                    }

                                    Text(
                                        isLoading
                                        ? "Please wait..."
                                        : "Enter Garage"
                                    )
                                    .fontWeight(.semibold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                            }
                            .foregroundStyle(.white)
                            .background(
                                LinearGradient(
                                    colors: [
                                        .blue,
                                        .blue.opacity(0.8)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(
                                RoundedRectangle(cornerRadius: 13)
                            )
                            .disabled(isBusy)
                        }
                        .padding(24)
                        .background(.ultraThinMaterial)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 15)
                        )

                        // MARK: - Social Login

                        HStack(spacing: 16) {

                            // Apple Sign-In

                            socialButton(
                                icon: "apple.logo",
                                title: "Apple"
                            ) {

                                message = "Apple sign-in is not configured yet."
                                showMessage = true
                            }

                            // Google Sign-In

                            socialButton(
                                icon: "g.circle.fill",
                                title: "Google",
                                loading: isGoogleLoading
                            ) {

                                signInWithGoogle()
                            }
                        }
                        .disabled(isBusy)

                        // MARK: - Sign Up Navigation

                        HStack(spacing: 4) {

                            Text("Don't have an account?")

                            NavigationLink {

                                SignupView()

                            } label: {

                                Text("Sign Up")
                            }
                        }
                        .font(.footnote)
                        .disabled(isBusy)

                        Spacer(minLength: 30)
                    }
                    .padding()
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationBarBackButtonHidden(true)

            // MARK: - Alert

            .alert(
                "AutoPilot",
                isPresented: $showMessage
            ) {

                Button("OK", role: .cancel) {}

            } message: {

                Text(message)
            }
        }
    }

    // MARK: - Firebase Email Login

    private func login() {

        guard !isBusy else {
            return
        }

        let cleanEmail = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard cleanEmail.contains("@"),
              !password.isEmpty else {

            showError(
                "Enter a valid email address and password."
            )

            return
        }

        isLoading = true

        Auth.auth().signIn(
            withEmail: cleanEmail,
            password: password
        ) { result, error in

            DispatchQueue.main.async {

                isLoading = false

                if let error = error {

                    showError(
                        authErrorMessage(error)
                    )

                    return
                }

                guard let user = result?.user else {

                    showError("Unable to sign in.")

                    return
                }

                completeLogin(user: user)
            }
        }
    }

    // MARK: - Google Sign-In

    @MainActor
    private func signInWithGoogle() {

        guard !isBusy else {
            return
        }

        // Get Firebase OAuth Client ID

        guard let clientID =
                FirebaseApp.app()?.options.clientID else {

            showError(
                "Google Sign-In configuration is missing."
            )

            return
        }

        // Get Presenting View Controller

        guard let presentingViewController =
                getRootViewController() else {

            showError(
                "Unable to open Google Sign-In."
            )

            return
        }

        isGoogleLoading = true

        // Configure Google Sign-In

        let configuration = GIDConfiguration(
            clientID: clientID
        )

        GIDSignIn.sharedInstance.configuration =
            configuration

        // Open Google Account Selection

        Task { @MainActor in

            defer {
                isGoogleLoading = false
            }

            do {

                let result = try await GIDSignIn
                    .sharedInstance
                    .signIn(
                        withPresenting: presentingViewController
                    )

                let googleUser = result.user

                // Get Google ID Token

                guard let idToken =
                        googleUser.idToken?.tokenString else {

                    showError(
                        "Unable to retrieve Google ID token."
                    )

                    return
                }

                let accessToken =
                    googleUser.accessToken.tokenString

                // Create Firebase Credential

                let credential = GoogleAuthProvider.credential(
                    withIDToken: idToken,
                    accessToken: accessToken
                )

                // Authenticate With Firebase

                let authResult = try await Auth.auth()
                    .signIn(with: credential)

                // Complete Login

                completeLogin(user: authResult.user)

            } catch {

                let nsError = error as NSError

                // Ignore User Cancellation

                if nsError.domain == kGIDSignInErrorDomain &&
                    nsError.code == -5 {

                    return
                }

                if nsError.domain == AuthErrorDomain {

                    showError(
                        authErrorMessage(error)
                    )

                } else {

                    showError(
                        error.localizedDescription
                    )
                }
            }
        }
    }

    // MARK: - Complete Authentication

    private func completeLogin(user: FirebaseAuth.User) {

        // Prevent stale authentication callbacks

        guard Auth.auth().currentUser?.uid == user.uid else {
            return
        }

        let userEmail = user.email ?? ""

        let userName: String

        if let displayName = user.displayName,
           !displayName.isEmpty {

            userName = displayName

        } else if !userEmail.isEmpty {

            userName = userEmail
                .components(separatedBy: "@")
                .first ?? "AutoPilot User"

        } else {

            userName = "AutoPilot User"
        }

        // Save Local Profile Cache

        UserDefaults.standard.set(
            userEmail,
            forKey: "autopilot.profile.email"
        )

        UserDefaults.standard.set(
            userName,
            forKey: "autopilot.profile.name"
        )

        // Clear Password

        password = ""

        print("AutoPilot: Login successful")

        // IMPORTANT:
        // No manual navigation is required.
        // AutoPilotApp observes Firebase Authentication
        // and automatically displays HomeView.
    }

    // MARK: - Password Reset

    private func resetPassword() {

        guard !isBusy else {
            return
        }

        let cleanEmail = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard cleanEmail.contains("@") else {

            showError(
                "Enter your email address first to reset your password."
            )

            return
        }

        isLoading = true

        Auth.auth().sendPasswordReset(
            withEmail: cleanEmail
        ) { error in

            DispatchQueue.main.async {

                isLoading = false

                if let error = error {

                    message = authErrorMessage(error)

                } else {

                    message = """
                    If an account exists for this email,
                    a password reset email will be sent.
                    """
                }

                showMessage = true
            }
        }
    }

    // MARK: - Social Buttons

    private func socialButton(
        icon: String,
        title: String,
        loading: Bool = false,
        action: @escaping () -> Void
    ) -> some View {

        Button(action: action) {

            HStack(spacing: 8) {

                if loading {

                    ProgressView()

                } else {

                    Image(systemName: icon)
                }

                Text(
                    loading
                    ? "Signing In..."
                    : title
                )
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(
                RoundedRectangle(cornerRadius: 18)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Presenting View Controller

    @MainActor
    private func getRootViewController() -> UIViewController? {

        guard let windowScene = UIApplication.shared
            .connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: {
                $0.activationState == .foregroundActive
            }),

              let rootViewController = windowScene.windows
            .first(where: { $0.isKeyWindow })?
            .rootViewController else {

            return nil
        }

        var topController = rootViewController

        while let presented =
                topController.presentedViewController {

            topController = presented
        }

        return topController
    }

    // MARK: - Show Error

    private func showError(_ errorMessage: String) {

        message = errorMessage
        showMessage = true
    }

    // MARK: - Firebase Error Messages

    private func authErrorMessage(
        _ error: Error
    ) -> String {

        let code = AuthErrorCode(
            rawValue: (error as NSError).code
        )

        switch code {

        case .wrongPassword, .invalidCredential:

            return "The email or password is incorrect. Please try again."

        case .userNotFound:

            return "No account was found for this email. Please sign up first."

        case .invalidEmail:

            return "Please enter a valid email address."

        case .tooManyRequests:

            return "Too many attempts. Please wait a while and try again."

        case .networkError:

            return "Network error. Check your internet connection."

        case .userDisabled:

            return "This account has been disabled."

        case .operationNotAllowed:

            return "This sign-in method is not enabled in Firebase."

        case .accountExistsWithDifferentCredential:

            return "An account already exists with this email using a different sign-in method."

        default:

            return error.localizedDescription
        }
    }
}

// MARK: - Preview

#Preview {

    LoginView()
}
