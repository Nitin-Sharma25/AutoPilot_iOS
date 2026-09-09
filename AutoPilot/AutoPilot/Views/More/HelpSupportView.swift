//
//  HelpSupportView.swift
//  AutoPilot
//
//  Created by Nitin on 09/09/26.
//

import SwiftUI

struct HelpSupportView: View {

    @Environment(\.dismiss) private var dismiss

    var body: some View {

        ZStack {

            backgroundBubbles()

            ScrollView {

                VStack(spacing: 20) {

                    HeaderView(
                        title: "Help & Support",
                        dismiss: dismiss
                    )

                   

                        VStack(spacing: 0) {

                            HelpRow(
                                icon: "questionmark.circle.fill",
                                title: "Frequently Asked Questions"
                            )

                            Divider()

                            HelpRow(
                                icon: "book.fill",
                                title: "Vehicle Care Guide"
                            )

                            Divider()

                            HelpRow(
                                icon: "envelope.fill",
                                title: "Contact Support"
                            )

                            Divider()

                            HelpRow(
                                icon: "exclamationmark.bubble.fill",
                                title: "Report a Problem"
                            )
                        }.glassCard()
                    

               

                        VStack(spacing: 10) {

                            Image(systemName: "car.fill")
                                .font(.largeTitle)
                                .foregroundStyle(.blue)

                            Text("AutoPilot Support")
                                .font(.headline)

                            Text("We're here to help you keep your vehicle healthy.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }.glassCard()
                    
                }
                .padding()
            }
        }
        .navigationBarHidden(true)
    }
}

struct HelpRow: View {

    let icon: String
    let title: String

    var body: some View {

        HStack {

            Image(systemName: icon)
                .foregroundStyle(.blue)
                .frame(width: 32)

            Text(title)

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 15)
    }
}

#Preview {
    HelpSupportView()
}
