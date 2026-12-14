import SwiftUI
import UserNotifications

struct RemindersView: View {
    let vehicle: Vehicle
    @EnvironmentObject private var store: VehicleStore
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var date = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
    @State private var notes = ""
    @State private var showAdd = false
    @State private var showValidation = false
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    var body: some View {
        ZStack {
            backgroundBubbles()
            ScrollView {
                VStack(spacing: 16) {
                    HStack { Text("Reminders").font(.title2.bold()); Spacer(); Button { showAdd.toggle() } label: { Image(systemName: "plus").font(.title3).frame(width: 42, height: 42).background(.ultraThinMaterial).clipShape(Circle()) } }
                    if showAdd {
                        VStack(alignment: .leading, spacing: 12) {
                            TextField("Reminder title", text: $title).padding().background(.white.opacity(0.25)).clipShape(RoundedRectangle(cornerRadius: 14))
                            DatePicker("Due date", selection: $date, in: Date()..., displayedComponents: .date)
                            TextField("Notes (optional)", text: $notes, axis: .vertical).lineLimit(2...4).padding().background(.white.opacity(0.25)).clipShape(RoundedRectangle(cornerRadius: 14))
                            if showValidation { Text("Enter a reminder title.").font(.caption).foregroundStyle(.red) }
                            Button("Save Reminder") {
                                guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { showValidation = true; return }
                                let reminder = VehicleReminder(vehicleID: vehicle.id, title: title, date: date, notes: notes)
                                store.addReminder(reminder)
                                scheduleNotification(for: reminder)
                                title = ""; notes = ""; showAdd = false; showValidation = false
                            }.buttonStyle(.borderedProminent).tint(.blue)
                        }.glassCard()
                    }
                    let reminders = store.reminders(for: vehicle)
                    if reminders.isEmpty && !showAdd { Text("No reminders yet. Tap + to add maintenance, insurance or document due dates.").multilineTextAlignment(.center).foregroundStyle(.secondary).padding(24).glassCard() }
                    ForEach(reminders) { reminder in
                        HStack(spacing: 12) {
                            Image(systemName: "bell.badge.fill").foregroundStyle(.blue).frame(width: 44, height: 44).background(.blue.opacity(0.12)).clipShape(Circle())
                            VStack(alignment: .leading, spacing: 4) { Text(reminder.title).font(.headline); Text(reminder.date.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(.secondary); if !reminder.notes.isEmpty { Text(reminder.notes).font(.caption).foregroundStyle(.secondary) } }
                            Spacer()
                            Button(role: .destructive) {
                                UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [reminder.id.uuidString])
                                store.deleteReminder(reminder)
                            } label: { Image(systemName: "trash") }
                        }.glassCard()
                    }
                }.padding()
            }
        }
    }

    private func scheduleNotification(for reminder: VehicleReminder) {
        guard notificationsEnabled else { return }
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            var components = Calendar.current.dateComponents([.year, .month, .day], from: reminder.date)
            components.hour = 9
            components.minute = 0
            let content = UNMutableNotificationContent()
            content.title = "AutoPilot Reminder"
            content.body = reminder.title
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(identifier: reminder.id.uuidString, content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request)
        }
    }
}
#Preview { NavigationStack { RemindersView(vehicle: Vehicle(name: "Honda", model: "City", registration: "GJ01AB1234")).environmentObject(VehicleStore()) } }
