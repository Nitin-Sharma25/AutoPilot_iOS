import SwiftUI

struct RecentExpensesView: View {
    @EnvironmentObject private var store: VehicleStore
    let vehicle: Vehicle
    private var records: [ExpenseRecord] { Array(store.expenses(for: vehicle).prefix(5)) }
    var body: some View {
        VStack(spacing: 13) {
            HStack { Text("Recent Expenses").font(.headline); Spacer(); Text("\(store.expenses(for: vehicle).count) records").font(.caption).foregroundStyle(.secondary) }
            Divider()
            if records.isEmpty {
                Text("No expenses recorded yet. Add your first expense to see it here.").font(.subheadline).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 8)
            } else {
                ForEach(records) { record in
                    ExpenseRowView(icon: icon(for: record.category), title: record.title, subtitle: "\(record.category) • \(record.date.formatted(date: .abbreviated, time: .omitted))", amount: record.amount.formatted(.currency(code: "INR").precision(.fractionLength(0))), color: .blue)
                }
            }
        }.glassCard()
    }
    private func icon(for category: String) -> String { switch category { case "Fuel": return "fuelpump.fill"; case "Service": return "wrench.and.screwdriver.fill"; case "Insurance": return "shield.fill"; default: return "indianrupeesign.circle.fill" } }
}

struct ExpenseRowView: View {
    let icon: String; let title: String; let subtitle: String; let amount: String; let color: Color
    var body: some View {
        HStack {
            Image(systemName: icon).font(.title2).foregroundStyle(color).frame(width: 42)
            VStack(alignment: .leading, spacing: 4) { Text(title); Text(subtitle).foregroundStyle(.secondary).font(.caption) }
            Spacer(); Text(amount).bold()
        }.padding(.vertical, 8)
    }
}
#Preview { RecentExpensesView(vehicle: Vehicle(name: "Honda", model: "City", registration: "GJ01AB1234")).environmentObject(VehicleStore()) }
