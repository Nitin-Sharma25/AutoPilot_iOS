//
//  ProfileView.swift
//  AutoPilot
//
//  Created by Nitin on 09/09/26.
//

import SwiftUI

struct ProfileView: View {

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: VehicleStore
    @AppStorage("autopilot.profile.name") private var name = ""
    @AppStorage("autopilot.profile.email") private var email = ""
    @AppStorage("autopilot.profile.phone") private var phone = ""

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

                            Text("\(store.vehicles.count) Vehicle\(store.vehicles.count == 1 ? "" : "s")")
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
                        dismiss()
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
