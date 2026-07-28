//
//  DocumentsListView.swift
//  AutoPilot
//
//  Created by Nitin on 28/07/26.
//
import SwiftUI

struct DocumentsListView: View {

    var body: some View {

        VStack(spacing: 16) {

            HStack {

                Text("All Documents")
                    .font(.title3)
                    .fontWeight(.bold)

                Spacer()

                HStack(spacing: 4) {

                    Text("Sort by: Newest")

                    Image(systemName: "chevron.down")
                }
                .foregroundColor(.secondary)
            }

            DocumentRowView(
                icon: "doc.text.fill",
                iconColor: .green,
                title: "Registration Certificate (RC)",
                subtitle: "KA 05 JK 1234",
                date: "Added on 10 May 2025",
                status: "Valid",
                statusColor: .green
            )

            DocumentRowView(
                icon: "shield.fill",
                iconColor: .blue,
                title: "Insurance Certificate",
                subtitle: "Bajaj Allianz Insurance",
                date: "Added on 02 Jun 2025",
                status: "72 Days Left",
                statusColor: .blue
            )

            DocumentRowView(
                icon: "leaf.fill",
                iconColor: .purple,
                title: "PUC Certificate",
                subtitle: "Karnataka PUC",
                date: "Added on 18 May 2025",
                status: "171 Days Left",
                statusColor: .purple
            )

            DocumentRowView(
                icon: "wrench.and.screwdriver.fill",
                iconColor: .orange,
                title: "Service Bill",
                subtitle: "Royal Enfield Service Center",
                date: "Added on 01 Jun 2025",
                status: "View",
                statusColor: .orange
            )

            DocumentRowView(
                icon: "wrench.and.screwdriver.fill",
                iconColor: .orange,
                title: "Service Bill",
                subtitle: "Royal Enfield Service Center",
                date: "Added on 28 Apr 2025",
                status: "View",
                statusColor: .orange
            )
        }
    }
}

#Preview {
    DocumentsListView()
        .padding()
}
