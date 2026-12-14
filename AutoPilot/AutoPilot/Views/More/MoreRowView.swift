//
//  MoreRowView.swift
//  AutoPilot
//
//  Created by Nitin on 29/07/26.
//

import SwiftUI

struct MoreRowView: View {

    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String

    var body: some View {

        HStack(spacing: 15) { 

            ZStack {

                Circle()
                    .fill(.white.opacity(0.15))
                    .frame(width: 48, height: 48)

                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(iconColor)
            }

            VStack(alignment: .leading, spacing: 4) {

                Text(title)
                    .font(.headline)

                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    MoreRowView(
        icon: "bell.fill",
        iconColor: .blue,
        title: "Reminders",
        subtitle: "View and manage reminders"
    )
    .padding()
}
