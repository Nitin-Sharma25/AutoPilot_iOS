import SwiftUI

struct RecentActivityCard: View {
    @EnvironmentObject private var store: VehicleStore
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Recent Activity").font(.headline)
            let activities = makeActivities()
            if activities.isEmpty {
                Text("Your service and expense activity will appear here.").font(.subheadline).foregroundStyle(.secondary)
            } else {
                ForEach(activities.indices.prefix(4), id: \.self) { index in
                    ActivityRow(title: activities[index].0, date: activities[index].1)
                }
            }
        }.glassCard()
    }
    private func makeActivities() -> [(String, String)] {
        guard let vehicle = store.selectedVehicle else { return [] }
        let services = store.services(for: vehicle).map { ($0.type, $0.date) }
        let expenses = store.expenses(for: vehicle).map { ($0.title, $0.date) }
        return (services + expenses).sorted { $0.1 > $1.1 }.map { ($0.0, $0.1.formatted(date: .abbreviated, time: .omitted)) }
    }
}
#Preview { RecentActivityCard().environmentObject(VehicleStore()) }
