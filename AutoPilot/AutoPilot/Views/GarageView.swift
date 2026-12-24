//
//  GarageView.swift
//  AutoPilot
//
//  Created by Nitin on 15/07/26.
//
import SwiftUI

// MARK: - GARAGE VIEW

struct GarageView: View {

    @EnvironmentObject private var store: VehicleStore
    @State private var showAddVehicle = false

    var body: some View {
        NavigationStack {
            ZStack {
                backgroundGradient

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {

                        GarageHeader(
                            vehicleCount: store.vehicles.count
                        )

                        if let featured = store.selectedVehicle {
                            FeaturedVehicleCard(vehicle: featured)
                        } else {
                            VStack(spacing: 12) {

                                Image(systemName: "car.2.fill")
                                    .font(.system(size: 42))
                                    .foregroundStyle(.blue)

                                Text("Your garage is waiting")
                                    .font(.title3.bold())

                                Text("Add your first vehicle to start tracking maintenance and expenses.")
                                    .multilineTextAlignment(.center)
                                    .foregroundStyle(.secondary)

                                Button {
                                    showAddVehicle = true
                                } label: {
                                    Label("Add Vehicle", systemImage: "plus")
                                        .fontWeight(.semibold)
                                        .foregroundStyle(.white)
                                        .padding()
                                        .frame(maxWidth: .infinity)
                                        .background(Color.blue)
                                        .clipShape(
                                            RoundedRectangle(cornerRadius: 18)
                                        )
                                }
                            }
                            .padding(24)
                            .frame(maxWidth: .infinity)
                            .garageGlassCard()
                        }

                        VStack(alignment: .leading, spacing: 16) {

                            Text("All Vehicles")
                                .font(.headline)

                            if store.vehicles.isEmpty {
                                Text("Vehicles you add will appear here.")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .padding(.vertical, 8)
                            } else {
                                ForEach(store.vehicles) { vehicle in
                                    NavigationLink {
                                        VehicleDetailsView(vehicle: vehicle)
                                            .onAppear {
                                                store.select(vehicle)
                                            }
                                    } label: {
                                        GarageVehicleCard(vehicle: vehicle)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        Spacer(minLength: 120)
                    }
                    .padding()
                }

                // Floating Add Vehicle Button

                VStack {
                    Spacer()

                    HStack {
                        Spacer()

                        Button {
                            showAddVehicle = true
                        } label: {
                            Image(systemName: "plus")
                                .font(.title2.bold())
                                .foregroundStyle(.blue)
                                .frame(width: 64, height: 64)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                                .shadow(radius: 10)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal)

                    Spacer()
                        .frame(height: 90)
                }
            }
        }
        .fullScreenCover(isPresented: $showAddVehicle) {
            AddVehicle1()
                .environmentObject(store)
        }
    }
}

// MARK: - HEADER

struct GarageHeader: View {

    let vehicleCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            Text("My Garage")
                .font(.largeTitle.bold())

            Text("\(vehicleCount) Vehicle\(vehicleCount == 1 ? "" : "s")")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - FEATURED VEHICLE

struct FeaturedVehicleCard: View {

    let vehicle: Vehicle

    var body: some View {
        VStack(spacing: 20) {

            HStack {
                VStack(alignment: .leading, spacing: 8) {

                    Text("Featured Vehicle")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(vehicle.name)
                        .font(.title2.bold())

                    Text(vehicle.model)
                        .foregroundStyle(.secondary)

                    Text(vehicle.registration)
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.15))
                        .clipShape(Capsule())
                }

                Spacer()

                HealthRing(
                    progress: Double(vehicle.healthScore) / 100
                )
            }

            Image(systemName: vehicle.type.iconName)
                .resizable()
                .scaledToFit()
                .foregroundStyle(.blue.gradient)
                .frame(height: 110)
        }
        .garageGlassCard()
    }
}

// MARK: - VEHICLE CARD

struct GarageVehicleCard: View {

    let vehicle: Vehicle

    var body: some View {
        HStack(spacing: 16) {

            RoundedRectangle(cornerRadius: 18)
                .fill(.ultraThinMaterial)
                .frame(width: 70, height: 70)
                .overlay {
                    Image(systemName: vehicle.type.iconName)
                        .font(.title2)
                }

            VStack(alignment: .leading, spacing: 6) {

                Text(vehicle.name)
                    .font(.headline)

                Text(vehicle.model)
                    .foregroundStyle(.secondary)

                Text(vehicle.registration)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack {
                Text("\(vehicle.healthScore)%")
                    .font(.headline.bold())

                Text("Health")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Image(systemName: "chevron.right")
                .foregroundStyle(.secondary)
        }
        .padding()
        .garageGlassCard()
    }
}

// MARK: - HEALTH RING

struct HealthRing: View {

    let progress: Double

    var body: some View {
        ZStack {

            Circle()
                .stroke(
                    Color.gray.opacity(0.15),
                    lineWidth: 10
                )

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(
                        colors: [.blue, .purple],
                        center: .center
                    ),
                    style: StrokeStyle(
                        lineWidth: 10,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))

            VStack {
                Text("\(Int(progress * 100))%")
                    .font(.headline.bold())

                Text("Health")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 90, height: 90)
    }
}

// MARK: - GLASS EFFECT

struct GarageGlassCardModifier: ViewModifier {

    func body(content: Content) -> some View {
        content
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 28,
                    style: .continuous
                )
            )
            .overlay {
                RoundedRectangle(cornerRadius: 28)
                    .stroke(
                        Color.white.opacity(0.25),
                        lineWidth: 1
                    )
            }
    }
}

extension View {

    func garageGlassCard() -> some View {
        modifier(GarageGlassCardModifier())
    }
}

// MARK: - BACKGROUND

extension GarageView {

    var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color.blue.opacity(0.18),
                Color.white,
                Color.white
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

// MARK: - PLACEHOLDERS

struct VehicleDetailsPlaceholderView: View {

    let vehicle: Vehicle

    var body: some View {
        Text(vehicle.name)
            .navigationTitle("Vehicle Details")
    }
}

struct AddVehiclePlaceholderView: View {

    var body: some View {
        NavigationStack {
            Text("Add Vehicle")
                .navigationTitle("Add Vehicle")
        }
    }
}

// MARK: - PREVIEW

#Preview {
    GarageView()
        .environmentObject(VehicleStore())
}
