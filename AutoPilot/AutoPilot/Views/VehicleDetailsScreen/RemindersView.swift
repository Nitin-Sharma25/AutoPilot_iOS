
import SwiftUI
import UserNotifications

struct RemindersView: View {

    let vehicle: Vehicle

    @EnvironmentObject private var store: VehicleStore
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var date = Date().addingTimeInterval(3600)
    @State private var notes = ""

    @State private var showAdd = false
    @State private var showValidation = false
    @State private var validationMessage = ""

    @State private var editingReminder: VehicleReminder?

    @State private var showNotificationAlert = false
    @State private var notificationMessage = ""

    @State private var isSaving = false

    @AppStorage("notificationsEnabled")
    private var notificationsEnabled = true

    // MARK: - BODY

    var body: some View {

        ZStack {

            backgroundBubbles()
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {

                VStack(spacing: 16) {

                    headerSection

                    if showAdd {
                        reminderForm
                    }

                    let reminders = store.reminders(for: vehicle)

                    if reminders.isEmpty && !showAdd {
                        emptyState
                    }

                    ForEach(reminders) { reminder in
                        reminderCard(reminder)
                    }
                }
                .padding()
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .alert(
            "Reminder Notification",
            isPresented: $showNotificationAlert
        ) {

            Button("OK", role: .cancel) {}

        } message: {

            Text(notificationMessage)
        }
    }

    // MARK: - HEADER

    private var headerSection: some View {

        HStack {

            VStack(alignment: .leading, spacing: 5) {

                Text("Reminders")
                    .font(.title2.bold())

                Text(vehicle.displayName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {

                withAnimation(.easeInOut) {

                    if showAdd {
                        resetForm()
                    } else {
                        resetForm()
                        showAdd = true
                    }
                }

            } label: {

                Image(systemName: showAdd ? "xmark" : "plus")
                    .font(.title3)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
            .disabled(isSaving)
            .buttonStyle(.plain)
        }
    }

    // MARK: - REMINDER FORM

    private var reminderForm: some View {

        VStack(alignment: .leading, spacing: 18) {

            Text(
                editingReminder == nil
                    ? "New Reminder"
                    : "Edit Reminder"
            )
            .font(.headline)

            // Reminder Title

            VStack(alignment: .leading, spacing: 8) {

                Text("Reminder Title")
                    .font(.subheadline.weight(.semibold))

                TextField(
                    "e.g. Engine oil replacement",
                    text: $title
                )
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(
                    RoundedRectangle(cornerRadius: 14)
                )
            }

            Divider()

            // Date Selection

            DatePicker(
                "Due Date",
                selection: $date,
                in: Date()...,
                displayedComponents: .date
            )
            .font(.subheadline.weight(.medium))
            .tint(.blue)

            Divider()

            // Time Selection

            DatePicker(
                "Reminder Time",
                selection: $date,
                displayedComponents: .hourAndMinute
            )
            .font(.subheadline.weight(.medium))
            .tint(.blue)

            // Notes

            VStack(alignment: .leading, spacing: 8) {

                Text("Notes (Optional)")
                    .font(.subheadline.weight(.semibold))

                TextField(
                    "Add additional details...",
                    text: $notes,
                    axis: .vertical
                )
                .lineLimit(2...4)
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(
                    RoundedRectangle(cornerRadius: 14)
                )
            }

            notificationPreview

            if showValidation {

                HStack(alignment: .top, spacing: 8) {

                    Image(systemName: "exclamationmark.circle.fill")

                    Text(validationMessage)
                }
                .font(.footnote)
                .foregroundStyle(.red)
            }

            // Save Button

            Button {

                saveReminder()

            } label: {

                HStack {

                    if isSaving {

                        ProgressView()
                            .tint(.white)
                    }

                    Spacer()

                    Text(
                        isSaving
                            ? "Saving..."
                            : editingReminder == nil
                                ? "Save Reminder"
                                : "Update Reminder"
                    )
                    .fontWeight(.semibold)

                    Spacer()

                    Image(systemName: "checkmark")
                }
                .foregroundStyle(.white)
                .padding()
                .background(
                    LinearGradient(
                        colors: [.blue, .cyan],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 18)
                )
            }
            .disabled(isSaving)
            .opacity(isSaving ? 0.6 : 1)
        }
        .disabled(isSaving)
        .glassCard()
    }

    // MARK: - NOTIFICATION PREVIEW

    private var notificationPreview: some View {

        HStack(alignment: .top, spacing: 12) {

            Image(
                systemName: notificationsEnabled
                    ? "bell.badge.fill"
                    : "bell.slash.fill"
            )
            .foregroundStyle(.blue)
            .font(.title3)

            VStack(alignment: .leading, spacing: 5) {

                Text(
                    notificationsEnabled
                        ? "Notification scheduled for"
                        : "Notifications are disabled"
                )
                .font(.caption.weight(.semibold))

                if notificationsEnabled {

                    Text(
                        date.formatted(
                            date: .abbreviated,
                            time: .shortened
                        )
                    )
                    .font(.subheadline.weight(.medium))

                    Text("Subject to notification permission.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)

                } else {

                    Text("Your reminder will be saved without an alert.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()
        }
        .padding()
        .background(Color.blue.opacity(0.08))
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - EMPTY STATE

    private var emptyState: some View {

        VStack(spacing: 14) {

            Image(systemName: "bell.badge")
                .font(.system(size: 44))
                .foregroundStyle(.blue)

            Text("No Reminders Yet")
                .font(.title3.bold())

            Text("Add reminders for maintenance, insurance, servicing or document renewals.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            Button {

                withAnimation(.easeInOut) {
                    resetForm()
                    showAdd = true
                }

            } label: {

                Label(
                    "Add Reminder",
                    systemImage: "plus"
                )
                .fontWeight(.semibold)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .foregroundStyle(.white)
                .background(Color.blue)
                .clipShape(Capsule())
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .glassCard()
    }

    // MARK: - REMINDER CARD

    private func reminderCard(
        _ reminder: VehicleReminder
    ) -> some View {

        let isPast = reminder.date <= Date()

        return HStack(alignment: .top, spacing: 12) {

            Image(
                systemName: isPast
                    ? "clock.badge.exclamationmark"
                    : "bell.badge.fill"
            )
            .foregroundStyle(
                isPast ? Color.orange : Color.blue
            )
            .frame(width: 48, height: 48)
            .background(
                isPast
                    ? Color.orange.opacity(0.12)
                    : Color.blue.opacity(0.12)
            )
            .clipShape(Circle())

            VStack(alignment: .leading, spacing: 7) {

                Text(reminder.title)
                    .font(.headline)

                Label(
                    reminder.date.formatted(
                        date: .abbreviated,
                        time: .omitted
                    ),
                    systemImage: "calendar"
                )
                .font(.caption)
                .foregroundStyle(.secondary)

                Label(
                    reminder.date.formatted(
                        date: .omitted,
                        time: .shortened
                    ),
                    systemImage: "clock"
                )
                .font(.caption)
                .foregroundStyle(.secondary)

                if !reminder.notes.isEmpty {

                    Text(reminder.notes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Text(isPast ? "Due time passed" : "Upcoming")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(
                        isPast ? Color.orange : Color.blue
                    )
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        isPast
                            ? Color.orange.opacity(0.12)
                            : Color.blue.opacity(0.12)
                    )
                    .clipShape(Capsule())
            }

            Spacer()

            Menu {

                Button {

                    editReminder(reminder)

                } label: {

                    Label("Edit", systemImage: "pencil")
                }

                Button(role: .destructive) {

                    deleteReminder(reminder)

                } label: {

                    Label("Delete", systemImage: "trash")
                }

            } label: {

                Image(systemName: "ellipsis.circle")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                    .frame(width: 40, height: 40)
            }
            .disabled(isSaving)
        }
        .glassCard()
    }

    // MARK: - SAVE REMINDER

    private func saveReminder() {

        guard !isSaving else { return }

        let cleanTitle = title.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let cleanNotes = notes.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !cleanTitle.isEmpty else {

            showError("Please enter a reminder title.")
            return
        }

        // Remove hidden seconds from the selected time.

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: date
        )

        guard let scheduledDate = Calendar.current.date(
            from: components
        ),
        scheduledDate > Date() else {

            showError("Please select a future date and time.")
            return
        }

        guard let userID = store.currentUserID else {

            showError("Please sign in before saving a reminder.")
            return
        }

        isSaving = true
        showValidation = false

        var reminder = VehicleReminder(
            vehicleID: vehicle.id,
            title: cleanTitle,
            date: scheduledDate,
            notes: cleanNotes
        )

        // Preserve the original ID when editing.

        if let existingReminder = editingReminder {

            reminder.id = existingReminder.id

            guard let index = store.reminders.firstIndex(
                where: { $0.id == existingReminder.id }
            ) else {

                isSaving = false
                showError("This reminder no longer exists.")
                return
            }

            store.reminders[index] = reminder

        } else {

            store.addReminder(reminder)
        }

        guard store.reminders.contains(
            where: { $0.id == reminder.id }
        ) else {

            isSaving = false

            showError(
                store.syncError ?? "Unable to save the reminder."
            )

            return
        }

        Task { @MainActor in

            let message = await scheduleNotification(
                for: reminder,
                userID: userID
            )

            isSaving = false

            guard store.currentUserID == userID else {
                resetForm()
                return
            }

            withAnimation(.easeInOut) {
                resetForm()
            }

            if let message {

                notificationMessage = message
                showNotificationAlert = true
            }
        }
    }

    // MARK: - EDIT REMINDER

    private func editReminder(
        _ reminder: VehicleReminder
    ) {

        withAnimation(.easeInOut) {

            editingReminder = reminder

            title = reminder.title
            date = reminder.date
            notes = reminder.notes

            if date <= Date() {
                date = Date().addingTimeInterval(3600)
            }

            showValidation = false
            showAdd = true
        }
    }

    // MARK: - DELETE REMINDER

    private func deleteReminder(
        _ reminder: VehicleReminder
    ) {

        let identifier = reminder.id.uuidString

        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(
                withIdentifiers: [identifier]
            )

        UNUserNotificationCenter.current()
            .removeDeliveredNotifications(
                withIdentifiers: [identifier]
            )

        withAnimation(.easeInOut) {

            store.deleteReminder(reminder)

            if editingReminder?.id == reminder.id {
                resetForm()
            }
        }
    }

    // MARK: - SCHEDULE NOTIFICATION

    @MainActor
    private func scheduleNotification(
        for reminder: VehicleReminder,
        userID: String
    ) async -> String? {

        let center = UNUserNotificationCenter.current()
        let identifier = reminder.id.uuidString

        // Remove any previous notification for this reminder.

        center.removePendingNotificationRequests(
            withIdentifiers: [identifier]
        )

        center.removeDeliveredNotifications(
            withIdentifiers: [identifier]
        )

        guard notificationsEnabled else {

            return "Reminder saved. Notifications are disabled in AutoPilot settings."
        }

        do {

            let granted = try await center.requestAuthorization(
                options: [.alert, .sound, .badge]
            )

            guard granted else {

                return "Reminder saved, but notification permission is disabled. Enable notifications for AutoPilot in iPhone Settings."
            }

            guard store.currentUserID == userID else {
                return nil
            }

            guard reminder.date > Date() else {

                return "Reminder saved, but the selected notification time has already passed. Please edit the reminder."
            }

            // Notification Content

            let content = UNMutableNotificationContent()

            content.title = "AutoPilot Reminder"
            content.body = "\(vehicle.displayName): \(reminder.title)"
            content.sound = .default

            if !reminder.notes.isEmpty {
                content.subtitle = reminder.notes
            }

            // Use the exact selected date and time.

            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute, .second],
                from: reminder.date
            )

            let trigger = UNCalendarNotificationTrigger(
                dateMatching: components,
                repeats: false
            )

            guard trigger.nextTriggerDate() != nil else {

                return "Reminder saved, but a valid notification time could not be calculated."
            }

            let request = UNNotificationRequest(
                identifier: identifier,
                content: content,
                trigger: trigger
            )

            try await center.add(request)

            // Avoid retaining a newly scheduled notification
            // if the account changed during scheduling.

            guard store.currentUserID == userID else {

                center.removePendingNotificationRequests(
                    withIdentifiers: [identifier]
                )

                return nil
            }

            print("AutoPilot: Notification scheduled")
            print("Reminder: \(reminder.title)")
            print("Scheduled date: \(reminder.date)")

            return nil

        } catch {

            print(
                "Notification error: \(error.localizedDescription)"
            )

            return "Reminder saved, but the notification could not be scheduled. \(error.localizedDescription)"
        }
    }

    // MARK: - VALIDATION

    private func showError(_ message: String) {

        validationMessage = message

        withAnimation(.easeInOut) {
            showValidation = true
        }
    }

    // MARK: - RESET FORM

    private func resetForm() {

        title = ""
        notes = ""
        date = Date().addingTimeInterval(3600)

        editingReminder = nil

        showValidation = false
        validationMessage = ""
        showAdd = false
    }
}

// MARK: - PREVIEW

#Preview {

    NavigationStack {

        RemindersView(
            vehicle: Vehicle(
                name: "Honda",
                model: "City",
                registration: "GJ01AB1234"
            )
        )
        .environmentObject(VehicleStore())
    }
}
