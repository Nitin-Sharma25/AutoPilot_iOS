
//
//  SignUpView.swift
//  AutoPilot
//

import SwiftUI
import FirebaseAuth

struct SignupView: View {

    @Environment(\.dismiss) private var dismiss

    // MARK: - States

    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""

    @State private var agreedToTerms = false

    @State private var showValidation = false
    @State private var validationMessage = ""

    @State private var isLoading = false

    @State private var showPassword = false
    @State private var showConfirmPassword = false

    // MARK: - Body

    var body: some View {

        ZStack {

            // MARK: - Background

            LinearGradient(
                colors: [
                    Color.white,
                    Color.blue.opacity(0.08)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // MARK: - Floating Glass Blobs

            Circle()
                .fill(.blue.opacity(0.3))
                .frame(width: 220)
                .blur(radius: 30)
                .offset(x: -130, y: -300)

            Circle()
                .fill(.cyan.opacity(0.2))
                .frame(width: 180)
                .blur(radius: 30)
                .offset(x: 150, y: -220)

            ScrollView {

                VStack(spacing: 20) {

                    Spacer(minLength: 40)

                    // MARK: - Logo

                    VStack(spacing: 5) {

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

                    // MARK: - Signup Card

                    VStack(alignment: .leading, spacing: 19) {

                        VStack(alignment: .leading, spacing: 6) {

                            Text("Create Account")
                                .font(.title.bold())

                            Text("Join AutoPilot and simplify vehicle care")
                                .foregroundStyle(.secondary)
                        }

                        // MARK: - Full Name

                        glassField(
                            icon: "person",
                            placeholder: "Full Name",
                            text: $fullName,
                            isEmail: false
                        )

                        // MARK: - Email

                        glassField(
                            icon: "envelope",
                            placeholder: "Email Address",
                            text: $email,
                            isEmail: true
                        )

                        // MARK: - Password

                        passwordField(
                            placeholder: "Password",
                            text: $password,
                            isVisible: $showPassword
                        )

                        // MARK: - Confirm Password

                        passwordField(
                            placeholder: "Confirm Password",
                            text: $confirmPassword,
                            isVisible: $showConfirmPassword
                        )

                        // MARK: - Terms

                        Toggle(
                            "I agree to the Terms & Conditions",
                            isOn: $agreedToTerms
                        )
                        .font(.footnote)

                        // MARK: - Signup Button

                        Button {

                            createAccount()

                        } label: {

                            HStack(spacing: 10) {

                                if isLoading {

                                    ProgressView()
                                        .tint(.white)
                                }

                                Text(
                                    isLoading
                                    ? "Creating Account..."
                                    : "Create Account"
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
                                    .blue.opacity(0.7)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(
                            RoundedRectangle(
                                cornerRadius: 18
                            )
                        )
                        .disabled(isLoading)
                        .opacity(isLoading ? 0.7 : 1)
                    }
                    .padding(24)
                    .background(.ultraThinMaterial)
                    .clipShape(
                        RoundedRectangle(
                            cornerRadius: 30
                        )
                    )
                    .overlay {

                        RoundedRectangle(
                            cornerRadius: 30
                        )
                        .stroke(
                            .white.opacity(0.4),
                            lineWidth: 1
                        )
                    }

                    // MARK: - Login Link

                    HStack(spacing: 4) {

                        Text("Already have an account?")

                        Button("Sign in") {

                            dismiss()
                        }
                        .fontWeight(.semibold)
                    }
                    .font(.footnote)
                    .disabled(isLoading)

                    Spacer(minLength: 30)
                }
                .padding()
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)

        // MARK: - Validation Alert

        .alert(
            "Check your details",
            isPresented: $showValidation
        ) {

            Button("OK", role: .cancel) {}

        } message: {

            Text(validationMessage)
        }
    }

    // MARK: - Firebase Account Creation

    private func createAccount() {

        guard !isLoading else {
            return
        }

        let cleanName = fullName
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let cleanEmail = email
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        // Validate Full Name

        guard !cleanName.isEmpty else {

            showError("Please enter your full name.")

            return
        }

        // Validate Email

        guard cleanEmail.contains("@"),
              cleanEmail.contains("."),
              !cleanEmail.contains(" ") else {

            showError("Please enter a valid email address.")

            return
        }

        // Validate Password

        guard password.count >= 6 else {

            showError(
                "Password must contain at least 6 characters."
            )

            return
        }

        // Confirm Password

        guard password == confirmPassword else {

            showError("Passwords do not match.")

            return
        }

        // Validate Terms

        guard agreedToTerms else {

            showError(
                "Please accept the Terms & Conditions."
            )

            return
        }

        isLoading = true

        // MARK: - Create Firebase User

        Auth.auth().createUser(
            withEmail: cleanEmail,
            password: password
        ) { result, error in

            DispatchQueue.main.async {

                if let error = error {

                    isLoading = false

                    showError(
                        firebaseErrorMessage(error)
                    )

                    return
                }

                guard let user = result?.user else {

                    isLoading = false

                    showError(
                        "Unable to create account. Please try again."
                    )

                    return
                }

                guard Auth.auth().currentUser?.uid == user.uid else {

                    isLoading = false

                    return
                }

                // MARK: - Save Local Profile Cache

                UserDefaults.standard.set(
                    cleanName,
                    forKey: "autopilot.profile.name"
                )

                UserDefaults.standard.set(
                    cleanEmail,
                    forKey: "autopilot.profile.email"
                )

                // MARK: - Update Firebase Display Name

                let changeRequest =
                    user.createProfileChangeRequest()

                changeRequest.displayName = cleanName

                changeRequest.commitChanges { error in

                    DispatchQueue.main.async {

                        isLoading = false

                        guard Auth.auth().currentUser?.uid == user.uid else {
                            return
                        }

                        if let error = error {

                            print(
                                "Profile update failed: \(error.localizedDescription)"
                            )

                        } else {

                            print(
                                "Firebase profile updated successfully"
                            )
                        }

                        // Clear Password Fields

                        password = ""
                        confirmPassword = ""

                        print("Account created successfully")

                        // IMPORTANT:
                        // Firebase automatically authenticates
                        // newly registered users.
                        //
                        // AutoPilotApp observes the auth state
                        // and displays HomeView automatically.
                        //
                        // No manual navigation is required.
                    }
                }
            }
        }
    }

    // MARK: - Show Validation Error

    private func showError(_ message: String) {

        validationMessage = message
        showValidation = true
    }

    // MARK: - Firebase Error Handling

    private func firebaseErrorMessage(
        _ error: Error
    ) -> String {

        let errorCode = AuthErrorCode(
            rawValue: (error as NSError).code
        )

        switch errorCode {

        case .emailAlreadyInUse:

            return "An account already exists with this email address. Please sign in."

        case .invalidEmail:

            return "Please enter a valid email address."

        case .weakPassword:

            return "Your password is too weak. Please choose a stronger password."

        case .networkError:

            return "Network connection failed. Please check your internet connection."

        case .operationNotAllowed:

            return "Email and password registration is currently unavailable."

        case .tooManyRequests:

            return "Too many attempts. Please try again later."

        default:

            return error.localizedDescription
        }
    }

    // MARK: - Reusable Text Field

    private func glassField(
        icon: String,
        placeholder: String,
        text: Binding<String>,
        isEmail: Bool
    ) -> some View {

        HStack {

            Image(systemName: icon)
                .foregroundStyle(.secondary)

            TextField(
                placeholder,
                text: text
            )
            .textInputAutocapitalization(
                isEmail ? .never : .words
            )
            .keyboardType(
                isEmail ? .emailAddress : .default
            )
            .textContentType(
                isEmail ? .emailAddress : .name
            )
            .autocorrectionDisabled(isEmail)
        }
        .padding()
        .background(.white.opacity(0.7))
        .clipShape(
            RoundedRectangle(
                cornerRadius: 18
            )
        )
    }

    // MARK: - Reusable Password Field

    private func passwordField(
        placeholder: String,
        text: Binding<String>,
        isVisible: Binding<Bool>
    ) -> some View {

        HStack {

            Image(systemName: "lock")
                .foregroundStyle(.secondary)

            Group {

                if isVisible.wrappedValue {

                    TextField(
                        placeholder,
                        text: text
                    )

                } else {

                    SecureField(
                        placeholder,
                        text: text
                    )
                }
            }
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .textContentType(.newPassword)

            Button {

                isVisible.wrappedValue.toggle()

            } label: {

                Image(
                    systemName: isVisible.wrappedValue
                    ? "eye"
                    : "eye.slash"
                )
                .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(
                isVisible.wrappedValue
                ? "Hide password"
                : "Show password"
            )
        }
        .padding()
        .background(.white.opacity(0.7))
        .clipShape(
            RoundedRectangle(
                cornerRadius: 18
            )
        )
    }
}

// MARK: - Preview

#Preview {

    NavigationStack {

        SignupView()
    }
}
