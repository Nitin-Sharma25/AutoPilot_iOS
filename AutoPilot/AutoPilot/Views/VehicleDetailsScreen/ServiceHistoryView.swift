//
//  ServiceHistoryView.swift
//  AutoPilot
//
//  Created by Nitin on 09/09/26.
//

import SwiftUI

struct ServiceHistoryView: View {

    @Environment(\.dismiss) private var dismiss

    let services = [
        Service(
            type: "General Service",
            date: "15 Apr 2025",
            mileage: "6,245 km",
            cost: "₹800",
            icon: "wrench.and.screwdriver.fill"
        ),
        Service(
            type: "Engine Oil Change",
            date: "10 Jan 2025",
            mileage: "5,100 km",
            cost: "₹500",
            icon: "drop.fill"
        ),
        Service(
            type: "Brake Pad Replacement",
            date: "22 Nov 2024",
            mileage: "4,320 km",
            cost: "₹1,500",
            icon: "circle.dashed"
        )
    ]

    var body: some View {

        ZStack {

            backgroundBubbles()

            ScrollView {

                VStack(alignment: .leading, spacing: 20) {

                    // MARK: Header

                    HStack {

                        NavigationLink {
                            VehicleDetailsView(
                                vehicle: Vehicle(
                                    name: "BMW",
                                    model: "M3",
                                    registration: "GJ01AB1234",
                                    healthScore: 92,
                                    imageName: "car"
                                )
                            )
                            
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.headline)
                                .foregroundStyle(.primary)
                                .frame(width: 44, height: 44)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                        }

                        Spacer()

                        Text("Service History")
                            .font(.title2.bold())

                        Spacer()

                        Color.clear
                            .frame(width: 44, height: 44)
                    }

                    // MARK: Vehicle

                  

                        HStack(spacing: 15) {

                            Image(systemName: "motorcycle.fill")
                                .font(.title2)
                                .foregroundStyle(.blue)
                                .frame(width: 55, height: 55)
                                .background(.blue.opacity(0.12))
                                .clipShape(Circle())

                            VStack(alignment: .leading, spacing: 4) {

                                Text("Classic 350")
                                    .font(.headline)

                                Text("Royal Enfield")
                                    .foregroundStyle(.secondary)

                                Text("KA 05 JK 1234")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()
                        }.glassCard()
                    

                    // MARK: Summary

                    HStack(spacing: 12) {

                        SummaryCard(
                            title: "Services",
                            value: "12",
                            icon: "wrench.fill"
                        )

                        SummaryCard(
                            title: "Total Spent",
                            value: "₹18.4K",
                            icon: "indianrupeesign"
                        )
                    }

                    Text("Service Records")
                        .font(.title3.bold())
                        .padding(.top, 5)

                    // MARK: Service List

                    ForEach(services) { service in
                        ServiceRow(service: service)
                    }

                    // MARK: Add Service

                    Button {

                    } label: {

                        HStack {
                            Image(systemName: "plus")
                            Text("Log Service")
                                .fontWeight(.semibold)
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [.blue, .indigo],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                }
                .padding()
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Models

struct Service: Identifiable {
    let id = UUID()
    let type: String
    let date: String
    let mileage: String
    let cost: String
    let icon: String
}

// MARK: - Service Row

struct ServiceRow: View {

    let service: Service

    var body: some View {

            HStack(spacing: 15) {

                Image(systemName: service.icon)
                    .foregroundStyle(.blue)
                    .frame(width: 45, height: 45)
                    .background(.blue.opacity(0.12))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 5) {

                    Text(service.type)
                        .font(.headline)

                    Text(service.date)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Text(service.mileage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(service.cost)
                    .font(.headline)
            }.glassCard()
        
    }
}

// MARK: - Summary Card

struct SummaryCard: View {

    let title: String
    let value: String
    let icon: String

    var body: some View {

            VStack(alignment: .leading, spacing: 8) {

                Image(systemName: icon)
                    .foregroundStyle(.blue)

                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(value)
                    .font(.title3.bold())
            }.glassCard()
            .frame(maxWidth: .infinity, alignment: .leading)
        
    }
}

#Preview{
    ServiceHistoryView()
}
