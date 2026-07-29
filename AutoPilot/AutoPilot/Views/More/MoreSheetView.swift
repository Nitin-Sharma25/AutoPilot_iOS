//
//  MoreSheetView.swift
//  AutoPilot
//
//  Created by Nitin on 29/07/26.
//
import SwiftUI

struct MoreSheetView: View {

    @Binding var showMore: Bool

    var body: some View {

        VStack(spacing: 18) {

            Capsule()
                .fill(.gray.opacity(0.35))
                .frame(width: 45, height: 5)

            HStack {
                Text("More")
                    .font(.title2.bold())

                Spacer()

                Button {

                    withAnimation(.spring()) {
                        showMore = false
                    }

                } label: {

                    Image(systemName: "xmark")
                        .font(.headline)
                        .frame(width: 40, height: 40)
                        .background(.white.opacity(0.18))
                        .clipShape(Circle())
                }
            }

            ProfileCardView()

            MoreRowView(
                icon: "bell.fill",
                iconColor: .blue,
                title: "Reminders",
                subtitle: "View and manage all reminders"
            )

            MoreRowView(
                icon: "person",
                iconColor: .blue,
                title: "Profile",
                subtitle: "Manage your profile information"
            )

            MoreRowView(
                icon: "gearshape",
                iconColor: .blue,
                title: "Settings",
                subtitle: "App preferences and configurations"
            )

            MoreRowView(
                icon: "questionmark.circle",
                iconColor: .blue,
                title: "Help & Support",
                subtitle: "FAQs, guides and contact support"
            )

            MoreRowView(
                icon: "info.circle",
                iconColor: .blue,
                title: "About AutoPilot",
                subtitle: "App version and information"
            )

            LogoutCardView()
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
        .clipShape(
            RoundedRectangle(
                cornerRadius: 34,
                
            )
        )
    }
}

#Preview {
    MoreSheetView(showMore: .constant(true))
        .padding(11)
}
