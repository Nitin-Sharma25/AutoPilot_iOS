import SwiftUI

struct RecentServiceCardView: View {
    @EnvironmentObject private var store: VehicleStore
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Service").fontWeight(.semibold)
            if let vehicle = store.selectedVehicle, let service = store.services(for: vehicle).first {
                Text(service.type).font(.headline)
                Text(service.date.formatted(date: .abbreviated, time: .omitted)).foregroundStyle(.secondary)
                Text("\(service.odometerKM.formatted()) km").font(.caption).foregroundStyle(.secondary)
                Text("Completed").font(.subheadline.weight(.semibold)).foregroundStyle(.green)
            } else {
                Text("No service logged yet").font(.headline)
                Text("Log a service from Vehicle Details → Service History.").font(.subheadline).foregroundStyle(.secondary)
            }
        }.frame(maxWidth: .infinity, alignment: .leading).glassCard()
    }
}

#Preview { RecentServiceCardView().environmentObject(VehicleStore()) }
