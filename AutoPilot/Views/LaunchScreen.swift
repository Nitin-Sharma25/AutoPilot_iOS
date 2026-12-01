
//
//  LaunchScreen.swift
//  AutoPilot
//
//  Created by Nitin on 07/07/26.
//

import SwiftUI

struct LaunchScreenView: View {

    @State private var navigateToLogin = false

    var body: some View {
        ZStack {
            // MARK: - Background
            backgroundBubbles()
                .ignoresSafeArea()

            VStack(spacing: 24) {

                Spacer()

                
              
                // MARK: - Logo
                ZStack {
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                }



                // MARK: - App Title
                VStack(spacing: 10) {
                    Text("AutoPilot")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundStyle(.primary)

                    Text("Smart Vehicle Care")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                // MARK: - Loader
                VStack(spacing: 12) {
                    ProgressView()
                        .tint(.blue)
                        .scaleEffect(1.1)

                    Text("Preparing your garage...")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Spacer()
                    .frame(height: 40)
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            navigateToLogin = true
        }
        .fullScreenCover(isPresented: $navigateToLogin) {
            LoginView()
        }
    }
}

#Preview {
    LaunchScreenView()
}
