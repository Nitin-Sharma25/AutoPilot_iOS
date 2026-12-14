import SwiftUI

struct QuickActionsView: View {
    let vehicle: Vehicle
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Quick Actions").fontWeight(.semibold)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                NavigationLink { ServiceHistoryView(vehicle: vehicle) } label: { ActionButton(icon: "list.clipboard", title: "Service History") }
                NavigationLink { DocumentsView() } label: { ActionButton(icon: "doc.text", title: "Documents") }
                NavigationLink { ExpensesView() } label: { ActionButton(icon: "indianrupeesign.circle", title: "Expenses") }
                NavigationLink { RemindersView(vehicle: vehicle) } label: { ActionButton(icon: "bell", title: "Reminders") }
            }
        }.glassCard()
    }
}

struct ActionButton: View {
    let icon: String
    let title: String
    var body: some View {
        VStack(spacing: 10) { Image(systemName: icon).font(.title); Text(title).multilineTextAlignment(.center).font(.subheadline.weight(.medium)) }
            .frame(maxWidth: .infinity, minHeight: 78).padding(10).background(.white.opacity(0.25)).clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

#Preview { NavigationStack { QuickActionsView(vehicle: Vehicle(name: "Honda", model: "City", registration: "GJ01AB1234")).environmentObject(VehicleStore()) } }
