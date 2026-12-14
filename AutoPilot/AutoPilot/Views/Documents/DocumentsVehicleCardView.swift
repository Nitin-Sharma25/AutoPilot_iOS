import SwiftUI

struct DocumentsVehicleCardView: View {
    @EnvironmentObject private var store: VehicleStore
    var body: some View {
        if let vehicle = store.selectedVehicle {
            HStack(spacing: 14) {
                Image(systemName: vehicle.type.iconName).resizable().scaledToFit().foregroundStyle(.blue.gradient).frame(width: 100, height: 90)
                VStack(alignment: .leading, spacing: 8) {
                    Text(vehicle.model).font(.title3.bold())
                    Text(vehicle.name).foregroundStyle(.secondary)
                    Text(vehicle.registration).font(.subheadline.weight(.semibold)).padding(.horizontal, 10).padding(.vertical, 6).background(.white.opacity(0.2)).clipShape(Capsule())
                }
                Spacer()
            }.glassCard()
        }
    }
}
#Preview { DocumentsVehicleCardView().environmentObject(VehicleStore()) }
