import SwiftUI

struct ExpenseVehicleCardView: View {
    @EnvironmentObject private var store: VehicleStore
    let vehicle: Vehicle
    private var total: Double { store.expenses(for: vehicle).filter { Calendar.current.isDate($0.date, equalTo: Date(), toGranularity: .month) }.reduce(0) { $0 + $1.amount } }
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: vehicle.type.iconName).resizable().scaledToFit().foregroundStyle(.blue.gradient).frame(width: 95, height: 80)
            VStack(alignment: .leading, spacing: 5) {
                Text(vehicle.model).font(.headline)
                Text(vehicle.name).font(.caption).foregroundStyle(.secondary)
                Text("This Month").foregroundStyle(.secondary)
                Text(total.formatted(.currency(code: "INR").precision(.fractionLength(0)))).font(.title2.bold())
            }
            Spacer(minLength: 0)
        }.glassCard()
    }
}
#Preview { ExpenseVehicleCardView(vehicle: Vehicle(name: "Honda", model: "City", registration: "GJ01AB1234")).environmentObject(VehicleStore()) }
