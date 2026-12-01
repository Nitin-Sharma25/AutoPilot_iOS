import SwiftUI

struct ExpensesView: View {
    @EnvironmentObject private var store: VehicleStore
    @State private var showAddExpense = false
    var body: some View {
        ZStack {
            backgroundBubbles()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack { Spacer(); Menu { Button("Add Expense") { showAddExpense = true } } label: { Image(systemName: "ellipsis").font(.title3) } }
                        Text("Expenses").font(.system(size: 38, weight: .bold))
                        Text("Track your vehicle expenses").foregroundStyle(.secondary)
                    }
                    if let vehicle = store.selectedVehicle {
                        ExpenseVehicleCardView(vehicle: vehicle)
                        ExpenseCategoryGridView(vehicle: vehicle)
                        RecentExpensesView(vehicle: vehicle)
                    } else {
                        VStack(spacing: 12) { Image(systemName: "car.2.fill").font(.largeTitle).foregroundStyle(.blue); Text("Add a vehicle first").font(.headline); Text("Your expenses are linked to a vehicle, so add one in Garage to get started.").multilineTextAlignment(.center).foregroundStyle(.secondary) }.padding().glassCard()
                    }
                }.padding().padding(.bottom, 100)
            }
            VStack { Spacer(); HStack { Spacer(); Button { showAddExpense = true } label: { Label("Add Expense", systemImage: "plus").fontWeight(.semibold).padding(.horizontal, 22).padding(.vertical, 16).background(.green).foregroundStyle(.white).clipShape(Capsule()).shadow(radius: 10) } }.padding() }
        }
        .sheet(isPresented: $showAddExpense) { NavigationStack { AddExpenseView().environmentObject(store) } }
    }
}

#Preview { ExpensesView().environmentObject(VehicleStore()) }
