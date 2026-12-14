//
//  AboutAutoPilotView.swift
//  AutoPilot
//
//  Created by Nitin on 09/09/26.
//
import SwiftUI

struct AboutAutoPilotView: View {

    @Environment(\.dismiss) private var dismiss

    var body: some View {

        ZStack {

            backgroundBubbles()

            VStack(spacing: 25) {

                HeaderView(
                    title: "About AutoPilot",
                    dismiss: dismiss
                )

                Spacer()

               

                    VStack(spacing: 15) {

                        Image(systemName: "car.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.blue)

                        Text("AutoPilot")
                            .font(.largeTitle.bold())

                        Text("Smart Vehicle Care")
                            .foregroundStyle(.secondary)

                        Text("Version 1.0.0")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Divider()

                        Text(
                            "AutoPilot helps you manage your vehicles, expenses, documents, services and maintenance reminders in one place."
                        )
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                    }.glassCard()
                

                Spacer()

                Text("Made with ❤️ using SwiftUI")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationBarHidden(true)
    }
}

#Preview {
    AboutAutoPilotView()
}
