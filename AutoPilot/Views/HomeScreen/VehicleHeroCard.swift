import SwiftUI
import UIKit

struct VehicleHeroCard: View {
    @EnvironmentObject private var store: VehicleStore
    var body: some View {
        Group {
            if let vehicle = store.selectedVehicle {
                VStack(spacing: 18) {
                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(vehicle.name.uppercased()).foregroundStyle(.secondary)
                            Text(vehicle.model).font(.title.bold())
                            Text(vehicle.registration).font(.caption.weight(.semibold)).padding(.horizontal, 10).padding(.vertical, 5).background(Color.blue.opacity(0.15)).clipShape(Capsule())
                        }
                        Spacer()
                        Menu {
                            Button("Switch Vehicle") {
                                if let next = store.vehicles.first(where: { $0.id != vehicle.id }) { store.select(next) }
                            }
                        } label: { Image(systemName: "ellipsis.circle").font(.title2) }
                    }
                    vehicleImage(vehicle).frame(height: 170)
                    HStack {
                        VehicleStat(icon: "fuelpump.fill", title: "Fuel Type", value: vehicle.fuelType)
                        Spacer()
                        VehicleStat(icon: "speedometer", title: "Odometer", value: "\(vehicle.odometerKM.formatted()) km")
                        Spacer()
                        VehicleStat(icon: "calendar", title: "Year", value: String(vehicle.year))
                    }
                }.glassCard()
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "car.2.fill").font(.system(size: 38)).foregroundStyle(.blue)
                    Text("Add your first vehicle").font(.title3.bold())
                    Text("Your vehicle details will appear here once you add one in Garage.").multilineTextAlignment(.center).foregroundStyle(.secondary)
                }.frame(maxWidth: .infinity).glassCard()
            }
        }
    }
    @ViewBuilder private func vehicleImage(_ vehicle: Vehicle) -> some View {
        if let data = vehicle.photoData, let image = UIImage(data: data) {
            Image(uiImage: image).resizable().scaledToFit()
        } else {
            Image(systemName: vehicle.type.iconName).resizable().scaledToFit().foregroundStyle(.blue.gradient).padding(24)
        }
    }
}

#Preview { VehicleHeroCard().environmentObject(VehicleStore()) }
