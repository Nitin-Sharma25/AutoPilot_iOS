//
//  DocumentsVehicleCardView.swift
//  AutoPilot
//
//  Created by Nitin on 28/07/26.
//

import SwiftUI

struct DocumentsVehicleCardView: View {

    var body: some View {

        HStack {

            Image("bike")
                .resizable()
                .scaledToFit()
                .frame(width: 180)

            VStack(alignment: .leading, spacing: 10) {

                Text("Classic 350")
                    .font(.title)
                    .fontWeight(.bold)

                Text("Royal Enfield")
                    .foregroundColor(.secondary)

                HStack {

                    Circle()
                        .fill(.green)
                        .frame(width: 8)

                    Text("Number Plate")
                        .font(.subheadline)
                }
                .padding(.horizontal,12)
                .padding(.vertical,8)
                .background(.white.opacity(0.2))
                .clipShape(Capsule())
            }

            Spacer()
        }
        .glassCard()
    }
}

#Preview {
    DocumentsVehicleCardView()
       
}
