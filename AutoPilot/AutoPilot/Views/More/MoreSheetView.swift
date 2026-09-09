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

        NavigationStack {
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
                
                NavigationLink{
                    ProfileView()
                } label: {
                    MoreRowView(
                        icon: "person",
                        iconColor: .blue,
                        title: "Profile",
                        subtitle: "Manage your profile information"
                    )
                }
                
                NavigationLink{
                    SettingsView()
                } label: {
                    MoreRowView(
                        icon: "gearshape",
                        iconColor: .blue,
                        title: "Settings",
                        subtitle: "App preferences and configurations"
                    )
                }
                
                NavigationLink{
                    HelpSupportView()
                } label: {
                    MoreRowView(
                        icon: "questionmark.circle",
                        iconColor: .blue,
                        title: "Help & Support",
                        subtitle: "FAQs, guides and contact support"
                    )
                }
                
                NavigationLink{
                    AboutAutoPilotView()
                } label: {
                    MoreRowView(
                        icon: "info.circle",
                        iconColor: .blue,
                        title: "About AutoPilot",
                        subtitle: "App version and information"
                    )
                }
                
                NavigationLink{
                    LoginView()
                } label: {
                    MoreRowView(
                        icon: "rectangle.portrait.and.arrow.right",
                        iconColor: .red,
                        title: "Logout",
                        subtitle: "Signout from your account"
                    )
                }
                
                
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
}

// MARK: - Header

struct HeaderView: View {

    let title: String
    let dismiss: DismissAction

    var body: some View {

        HStack {

            Button {
                dismiss()
            } label: {

                Image(systemName: "chevron.left")
                    .font(.headline)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }

            Spacer()

            Text(title)
                .font(.title2.bold())

            Spacer()

            Color.clear
                .frame(width: 44, height: 44)
        }
    }
}


// MARK: - Input Field

struct InputField: View {

    let title: String
    let icon: String

    @Binding var text: String

    var body: some View {

        HStack(spacing: 12) {

            Image(systemName: icon)
                .foregroundStyle(.blue)

            TextField(title, text: $text)
        }
        .padding()
        .background(.white.opacity(0.25))
        .clipShape(RoundedRectangle(cornerRadius: 15))
    }
}

#Preview {
    MoreSheetView(showMore: .constant(true))
        .padding(11)
}
