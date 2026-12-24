import SwiftUI
import UIKit

struct VehicleHeroCard: View {

    @EnvironmentObject private var store: VehicleStore

    // MARK: - States

    @State private var vehicleToEdit: Vehicle?
    @State private var vehicleToDelete: Vehicle?

    @State private var showDeleteConfirmation = false

    @State private var isDeleting = false

    @State private var showError = false
    @State private var errorMessage = ""

    // MARK: - Body

    var body: some View {

        Group {

            if let vehicle = store.selectedVehicle {

                VStack(spacing: 18) {

                    // MARK: Vehicle Header

                    vehicleHeader(vehicle)

                    // MARK: Vehicle Image

                    vehicleImage(vehicle)
                        .frame(height: 170)

                    // MARK: Vehicle Stats

                    vehicleStats(vehicle)
                }
                .glassCard()

            } else {

                emptyVehicleCard
            }
        }
        .disabled(isDeleting)

        // MARK: - Edit Vehicle Screen

        .fullScreenCover(item: $vehicleToEdit) { vehicle in

            NavigationStack {

                EditVehicleView(vehicle: vehicle)
                    .environmentObject(store)
            }
        }

        // MARK: - Delete Confirmation

        .alert(
            "Delete Vehicle?",
            isPresented: $showDeleteConfirmation,
            presenting: vehicleToDelete
        ) { vehicle in

            Button("Cancel", role: .cancel) {

                vehicleToDelete = nil
            }

            Button("Delete", role: .destructive) {

                deleteVehicle(vehicle)
            }

        } message: { vehicle in

            Text("""
                Are you sure you want to delete \
                \(vehicle.displayName)?

                Its associated expenses, service history, \
                document records and reminders will also be removed.

                This action cannot be undone.
                """)
        }

        // MARK: - Error Alert

        .alert(
            "AutoPilot",
            isPresented: $showError
        ) {

            Button("OK", role: .cancel) {}

        } message: {

            Text(errorMessage)
        }

        // MARK: - Loading Overlay

        .overlay {

            if isDeleting {

                ZStack {

                    RoundedRectangle(cornerRadius: 28)
                        .fill(.ultraThinMaterial)

                    VStack(spacing: 12) {

                        ProgressView()
                            .tint(.blue)

                        Text("Deleting vehicle...")
                            .font(.subheadline.weight(.semibold))
                    }
                }
            }
        }
    }

    // MARK: - Vehicle Header

    private func vehicleHeader(
        _ vehicle: Vehicle
    ) -> some View {

        HStack {

            VStack(alignment: .leading, spacing: 6) {

                Text(vehicle.name.uppercased())
                    .foregroundStyle(.secondary)

                Text(vehicle.model)
                    .font(.title.bold())

                Text(vehicle.registration)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.blue.opacity(0.15))
                    .clipShape(Capsule())
            }

            Spacer()

            // MARK: Vehicle Menu

            vehicleMenu(vehicle)
        }
    }

    // MARK: - Vehicle Menu

    private func vehicleMenu(
        _ vehicle: Vehicle
    ) -> some View {

        Menu {

            // MARK: Switch Vehicle

            Menu {

                ForEach(store.vehicles) { item in

                    Button {

                        store.select(item)

                    } label: {

                        if item.id == vehicle.id {

                            Label(
                                item.displayName,
                                systemImage: "checkmark"
                            )

                        } else {

                            Text(item.displayName)
                        }
                    }
                }

            } label: {

                Label(
                    "Switch Vehicle",
                    systemImage: "arrow.left.arrow.right"
                )
            }
            .disabled(store.vehicles.count < 2)

            Divider()

            // MARK: Edit Vehicle

            Button {

                vehicleToEdit = vehicle

            } label: {

                Label(
                    "Edit Vehicle",
                    systemImage: "pencil"
                )
            }

            // MARK: Delete Vehicle

            Button(role: .destructive) {

                vehicleToDelete = vehicle

                showDeleteConfirmation = true

            } label: {

                Label(
                    "Delete Vehicle",
                    systemImage: "trash"
                )
            }

        } label: {

            Image(systemName: "ellipsis.circle")
                .font(.title2)
                .foregroundStyle(.blue)
                .frame(width: 44, height: 44)
        }
        .accessibilityLabel("Vehicle Actions")
    }

    // MARK: - Vehicle Image

    @ViewBuilder
    private func vehicleImage(
        _ vehicle: Vehicle
    ) -> some View {

        if let data = vehicle.photoData,
           let image = UIImage(data: data) {

            Image(uiImage: image)
                .resizable()
                .scaledToFit()

        } else {

            Image(systemName: vehicle.type.iconName)
                .resizable()
                .scaledToFit()
                .foregroundStyle(.blue.gradient)
                .padding(24)
        }
    }

    // MARK: - Vehicle Stats

    private func vehicleStats(
        _ vehicle: Vehicle
    ) -> some View {

        HStack {

            VehicleStat(
                icon: "fuelpump.fill",
                title: "Fuel Type",
                value: vehicle.fuelType
            )

            Spacer()

            VehicleStat(
                icon: "speedometer",
                title: "Odometer",
                value: "\(vehicle.odometerKM.formatted()) km"
            )

            Spacer()

            VehicleStat(
                icon: "calendar",
                title: "Year",
                value: String(vehicle.year)
            )
        }
    }

    // MARK: - Empty Vehicle Card

    private var emptyVehicleCard: some View {

        VStack(spacing: 12) {

            Image(systemName: "car.2.fill")
                .font(.system(size: 38))
                .foregroundStyle(.blue)

            Text("Add your first vehicle")
                .font(.title3.bold())

            Text("""
                Your vehicle details will appear here \
                once you add one in Garage.
                """)
            .multilineTextAlignment(.center)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .glassCard()
    }

    // MARK: - Delete Vehicle Function

    private func deleteVehicle(
        _ vehicle: Vehicle
    ) {

        guard !isDeleting else {
            return
        }

        isDeleting = true

        Task { @MainActor in

            defer {

                isDeleting = false

                vehicleToDelete = nil
            }

            do {

                try await store.deleteVehicle(vehicle)

            } catch {

                errorMessage = error.localizedDescription

                showError = true
            }
        }
    }
}

// MARK: - Preview

#Preview {

    VehicleHeroCard()
        .environmentObject(VehicleStore())
        .padding()
}
