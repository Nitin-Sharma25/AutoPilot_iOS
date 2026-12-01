import SwiftUI
import UIKit

struct VehicleAdded: View {
    let vehicle: Vehicle
    @EnvironmentObject private var store: VehicleStore

    var body: some View {
        ZStack {
            backgroundBubbles()
            VStack(spacing: 26) {
                Spacer()
                ZStack {
                    Circle().fill(.ultraThinMaterial).frame(width: 130, height: 130)
                    Circle().stroke(.cyan.opacity(0.5), lineWidth: 2).frame(width: 130, height: 130)
                    Image(systemName: "checkmark").font(.system(size: 52, weight: .bold)).foregroundStyle(.green)
                }
                VStack(spacing: 8) {
                    Text("Vehicle added").font(.system(size: 34, weight: .bold))
                    Text("successfully!").font(.system(size: 34, weight: .bold)).foregroundStyle(.green)
                }
                HStack(spacing: 16) {
                    vehicleImage
                        .frame(width: 100, height: 86)
                    VStack(alignment: .leading, spacing: 7) {
                        Text(vehicle.model).font(.title3.bold())
                        Text(vehicle.name).foregroundStyle(.secondary)
                        Text(vehicle.registration).font(.subheadline.weight(.semibold))
                        Text("\(vehicle.year) • \(vehicle.type.rawValue)").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }.padding().background(.ultraThinMaterial).clipShape(RoundedRectangle(cornerRadius: 26))
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "checkmark.shield.fill").foregroundStyle(.green)
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Saved to your garage").font(.headline)
                        Text("You can now track services, reminders and expenses for this vehicle.").foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }.padding().background(.ultraThinMaterial).clipShape(RoundedRectangle(cornerRadius: 24))
                NavigationLink { HomeView(initialTab: 1) } label: {
                    HStack { Spacer(); Text("Go to Garage").font(.headline); Spacer(); Image(systemName: "arrow.right") }
                        .foregroundStyle(.white).padding().background(LinearGradient(colors: [.blue, .cyan], startPoint: .leading, endPoint: .trailing)).clipShape(RoundedRectangle(cornerRadius: 22))
                }
                NavigationLink { AddVehicle1() } label: {
                    Text("Add Another Vehicle").fontWeight(.semibold).foregroundStyle(.blue).frame(maxWidth: .infinity).padding(.vertical, 8)
                }
                Spacer()
            }.padding()
        }
        .navigationBarBackButtonHidden(true)
    }

    @ViewBuilder private var vehicleImage: some View {
        if let data = vehicle.photoData, let image = UIImage(data: data) {
            Image(uiImage: image).resizable().scaledToFill().clipShape(RoundedRectangle(cornerRadius: 16))
        } else {
            Image(systemName: vehicle.type.iconName).resizable().scaledToFit().foregroundStyle(.blue).padding(14)
        }
    }
}

#Preview {
    NavigationStack { VehicleAdded(vehicle: Vehicle(name: "Honda", model: "City", registration: "GJ 01 AB 1234", type: .car)).environmentObject(VehicleStore()) }
}
