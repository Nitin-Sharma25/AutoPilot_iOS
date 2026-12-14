import SwiftUI

struct VehicleDetailsView: View {
    let vehicle: Vehicle
    @EnvironmentObject private var store: VehicleStore
    @State private var selectedTab = 0
    @State private var showAddExpense = false
    private var vehicleExpenses: [ExpenseRecord] { store.expenses(for: vehicle) }
    private var totalExpenses: Double { vehicleExpenses.reduce(0) { $0 + $1.amount } }
    var body: some View {
        ZStack {
            backgroundBubbles()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    HStack { Text("Vehicle Details").font(.title3.weight(.semibold)); Spacer(); Menu { Button("Set as Default") { store.select(vehicle) } } label: { Image(systemName: "ellipsis.circle").font(.title2) } }
                    VehicleHeroCardView(vehicle: vehicle)
                    VehicleTabBarView(selectedTab: $selectedTab)
                    Group {
                        switch selectedTab {
                        case 0:
                            VStack(spacing: 16) { ReminderCardView(vehicle: vehicle); RecentServiceCardView() }
                        case 1:
                            VStack(alignment: .leading, spacing: 14) {
                                Text("Vehicle Stats").font(.headline)
                                HStack { VehicleInfoItem(icon: "calendar", title: "Model Year", value: String(vehicle.year)); Spacer(); VehicleInfoItem(icon: "fuelpump.fill", title: "Fuel", value: vehicle.fuelType); Spacer(); VehicleInfoItem(icon: "speedometer", title: "Odometer", value: "\(vehicle.odometerKM.formatted()) km") }.glassCard()
                                HStack { VStack(alignment: .leading, spacing: 6) { Text("Total Expenses").font(.caption).foregroundStyle(.secondary); Text(totalExpenses.formatted(.currency(code: "INR").precision(.fractionLength(0)))).font(.title2.bold()) }; Spacer(); VStack(alignment: .trailing, spacing: 6) { Text("Transactions").font(.caption).foregroundStyle(.secondary); Text("\(vehicleExpenses.count)").font(.title2.bold()) } }.glassCard()
                            }
                        default:
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Recent Activity").font(.headline)
                                let services = store.services(for: vehicle).map { (title: $0.type, date: $0.date, detail: "Service") }
                                let expenses = vehicleExpenses.map { (title: $0.title, date: $0.date, detail: $0.category) }
                                let activity = (services + expenses).sorted { $0.date > $1.date }
                                if activity.isEmpty { Text("No activity yet. Add an expense or log a service to see it here.").foregroundStyle(.secondary) }
                                ForEach(activity.indices.prefix(10), id: \.self) { index in
                                    let item = activity[index]
                                    HStack { VStack(alignment: .leading, spacing: 4) { Text(item.title).font(.subheadline.weight(.semibold)); Text(item.detail).font(.caption).foregroundStyle(.secondary) }; Spacer(); Text(item.date.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(.secondary) }.padding(.vertical, 6)
                                }
                            }.glassCard()
                        }
                    }
                    QuickActionsView(vehicle: vehicle)
                    Button { showAddExpense = true } label: { Label("Add Expense", systemImage: "plus").fontWeight(.semibold).frame(maxWidth: .infinity).padding().foregroundStyle(.white).background(LinearGradient(colors: [.blue, .cyan], startPoint: .leading, endPoint: .trailing)).clipShape(RoundedRectangle(cornerRadius: 20)) }
                }.padding()
            }
        }
        .sheet(isPresented: $showAddExpense) { NavigationStack { AddExpenseView(vehicle: vehicle).environmentObject(store) } }
        .onAppear { store.select(vehicle) }
    }
}

#Preview {
    NavigationStack { VehicleDetailsView(vehicle: Vehicle(name: "BMW", model: "M3", registration: "GJ01AB1234", type: .car)).environmentObject(VehicleStore()) }
}
