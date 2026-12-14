
//
//  LaunchScreen.swift
//  AutoPilot
//

import SwiftUI

struct LaunchScreenView: View {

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
                        .font(
                            .system(
                                size: 40,
                                weight: .bold
                            )
                        )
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
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
        }
    }
}

#Preview {
    LaunchScreenView()
}
