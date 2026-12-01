//
//  VehicleHeroCardView.swift
//  AutoPilot
//
//  Created by Nitin on 21/07/26.
//

import SwiftUI
import UIKit

        struct VehicleHeroCardView: View {
            
            let vehicle: Vehicle
            
            var body: some View {
                VStack(spacing: 20) {
                    
                    HStack {
                        
                        Group {
                            if let data = vehicle.photoData, let image = UIImage(data: data) { Image(uiImage: image).resizable().scaledToFit() }
                            else { Image(systemName: vehicle.type.iconName).resizable().scaledToFit().foregroundStyle(.blue.gradient) }
                        }.frame(width: 140, height: 120)
                        
                        VStack(alignment: .leading, spacing: 10) {
                            
                            Text(vehicle.model)
                                .font(.largeTitle)
                                .fontWeight(.bold)
                            
                            Text(vehicle.name)
                                .foregroundColor(.secondary)
                            
                            HStack {
                                Circle()
                                    .fill(.green)
                                    .frame(width: 6)
                                
                                Text(vehicle.registration)
                            }
                            .padding(.horizontal, 2)
                            .padding(.vertical, 8)
                            .clipShape(Capsule())
                        }
                        
                        Spacer()
                    }
                    
                    HStack {
                        
                        VehicleInfoItem(
                            icon: "calendar",
                            title: "Model Year",
                            value: String(vehicle.year)
                        )
                        
                        Spacer()
                        
                        VehicleInfoItem(
                            icon: "fuelpump",
                            title: "Fuel Type",
                            value: vehicle.fuelType
                        )
                        
                        Spacer()
                        
                        VehicleInfoItem(
                            icon: "gauge",
                            title: "Odometer",
                            value: "\(vehicle.odometerKM.formatted()) km"
                        )
                    }
                }
                .glassCard()
            }
        }


#Preview {
    VehicleHeroCardView(
        vehicle: Vehicle(
            name: "BMW",
            model: "M3",
            registration: "GJ01AB1234",
            healthScore: 92,
            imageName: "car"
        )
    )
}
