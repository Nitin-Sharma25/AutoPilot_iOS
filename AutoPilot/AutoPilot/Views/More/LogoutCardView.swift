//
//  LogoutCardView.swift
//  AutoPilot
//
//  Created by Nitin on 29/07/26.
//

import SwiftUI

struct LogoutCardView: View {

    var body: some View {

        Button {

        } label: {

            HStack(spacing: 16) {

                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .foregroundColor(.red)

                VStack(alignment: .leading, spacing: 4) {

                    Text("Logout")
                        .font(.headline)
                        .foregroundColor(.red)

                    Text("Sign out from your account")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()
            }
            .glassCard()
        }
    }
}

#Preview {
    LogoutCardView()
        .padding()
}
