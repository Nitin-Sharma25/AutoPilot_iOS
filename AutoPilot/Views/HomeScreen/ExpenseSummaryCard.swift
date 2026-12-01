import SwiftUI

struct ExpenseSummaryCard: View {
    @EnvironmentObject private var store: VehicleStore
    private var total: Double {
        guard let vehicle = store.selectedVehicle else { return 0 }
        return store.expenses(for: vehicle).filter { Calendar.current.isDate($0.date, equalTo: Date(), toGranularity: .month) }.reduce(0) { $0 + $1.amount }
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Expenses This Month", systemImage: "indianrupeesign.circle.fill").font(.subheadline)
            Text(total.formatted(.currency(code: "INR").precision(.fractionLength(0)))).font(.title2.bold())
            Text("Based on saved expenses").font(.caption).foregroundStyle(.secondary)
            Spacer(minLength: 0)
        }.frame(height: 145).frame(maxWidth: .infinity, alignment: .leading).glassCard()
    }
}
