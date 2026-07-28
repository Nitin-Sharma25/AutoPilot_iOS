//
//  DocumentRowView.swift
//  AutoPilot
//
//  Created by Nitin on 28/07/26.
//

import SwiftUI

struct DocumentRowView: View {

    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    let date: String
    let status: String
    let statusColor: Color

    var body: some View {

        HStack(spacing: 16) {

            ZStack {

                RoundedRectangle(cornerRadius: 18)
                    .fill(.white.opacity(0.15))
                    .frame(width: 64, height: 64)

                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(iconColor)
            }

            VStack(alignment: .leading, spacing: 6) {

                Text(title)
                    .font(.headline)

                Text(subtitle)
                    .foregroundColor(.secondary)

                Text(date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 8) {

                Text(status)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(statusColor)

                Image(systemName: "ellipsis")
                    .foregroundColor(.secondary)
            }
        }
        .glassCard()
    }
}

#Preview {
    DocumentRowView(
        icon: "shield.fill",
        iconColor: .blue,
        title: "Insurance Certificate",
        subtitle: "Bajaj Allianz Insurance",
        date: "Added on 02 Jun 2025",
        status: "72 Days Left",
        statusColor: .blue
    )
    .padding()
}
