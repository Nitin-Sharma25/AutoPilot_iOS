import SwiftUI

struct ReminderCardView: View {
    @EnvironmentObject private var store: VehicleStore
    let vehicle: Vehicle
    @State private var showReminders = false
    private var upcoming: [VehicleReminder] { store.reminders(for: vehicle).filter { $0.date >= Calendar.current.startOfDay(for: Date()) }.prefix(2).map { $0 } }
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack { Text("Upcoming Reminders").fontWeight(.semibold); Spacer(); Button("Manage") { showReminders = true }.font(.subheadline) }
            if upcoming.isEmpty {
                Text("No upcoming reminders. Add one to keep track of renewals and maintenance.").font(.subheadline).foregroundStyle(.secondary)
            } else {
                ForEach(upcoming) { reminder in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) { Text(reminder.title).font(.subheadline.weight(.medium)); Text(reminder.date.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(.secondary) }
                        Spacer()
                        let days = Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Date()), to: Calendar.current.startOfDay(for: reminder.date)).day ?? 0
                        Text(days == 0 ? "Today" : "\(days) days").font(.caption.weight(.semibold)).foregroundStyle(days <= 7 ? .orange : .blue)
                    }.padding(10).background(.white.opacity(0.2)).clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
        }.glassCard().sheet(isPresented: $showReminders) { NavigationStack { RemindersView(vehicle: vehicle).environmentObject(store) } }
    }
}

#Preview { ReminderCardView(vehicle: Vehicle(name: "Honda", model: "City", registration: "GJ01AB1234")).environmentObject(VehicleStore()) }
