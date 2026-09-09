//
//  ProfileView.swift
//  AutoPilot
//
//  Created by Nitin on 09/09/26.
//

import SwiftUI

struct ProfileView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var name = "Nitin Sharma"
    @State private var email = "nitin.sharma@email.com"
    @State private var phone = "+91 98765 43210"

    var body: some View {

        ZStack {

            backgroundBubbles()

            ScrollView {

                VStack(spacing: 22) {

                    // MARK: Header

                    HStack {

                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "chevron.left")
                                .frame(width: 44, height: 44)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                        }

                        Spacer()

                        Text("Profile")
                            .font(.title2.bold())

                        Spacer()

                        Color.clear.frame(width: 44)
                    }

                    // MARK: Profile Card

               

                        VStack(spacing: 12) {

                            Image(systemName: "person.crop.circle.fill")
                                .font(.system(size: 80))
                                .foregroundStyle(.blue)

                            Text(name)
                                .font(.title2.bold())

                            Text("2 Vehicles")
                                .foregroundStyle(.secondary)
                        
                        .frame(maxWidth: .infinity)
                        }.glassCard()

                    // MARK: Personal Information

                    

                        VStack(alignment: .leading, spacing: 18) {

                            Text("Personal Information")
                                .font(.headline)

                            InputField(
                                title: "Name",
                                icon: "person.fill",
                                text: $name
                            )

                            InputField(
                                title: "Email",
                                icon: "envelope.fill",
                                text: $email
                            )

                            InputField(
                                title: "Phone",
                                icon: "phone.fill",
                                text: $phone
                            )
                        }.glassCard()
                    

                    Button("Save Changes") {

                    }
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.blue)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                .padding()
            }
        }
        .navigationBarHidden(true)
    }
}
