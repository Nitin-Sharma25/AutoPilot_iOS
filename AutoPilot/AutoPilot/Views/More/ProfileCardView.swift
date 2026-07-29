//
//  ProfileCardView.swift
//  AutoPilot
//
//  Created by Nitin on 29/07/26.
//

import SwiftUI

struct ProfileCardView: View {

    var body: some View {

        HStack(spacing: 16) {

            Image("car") 
                .resizable()
                .scaledToFill()
                .frame(width: 58, height: 58)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 5) {

                Text("Nitin Sharma")
                    .font(.headline)

                Text("nitin.sharma@email.com")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                HStack(spacing: 5) {

                    Image(systemName: "car.fill")
                        .font(.caption)

                    Text("2 Vehicles")
                        .font(.caption)
                }
                .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .glassCard()
    }
}

#Preview {
    ProfileCardView()
        .padding()
}
