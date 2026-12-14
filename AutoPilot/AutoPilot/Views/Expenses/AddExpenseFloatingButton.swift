import SwiftUI

struct AddExpenseFloatingButton: View {
    @EnvironmentObject private var store: VehicleStore
    @State private var showAddExpense = false
    var body: some View {
        Button { showAddExpense = true } label: {
            Label("Add Expense", systemImage: "plus").fontWeight(.semibold).padding(.horizontal, 24).padding(.vertical, 16).background(.green).foregroundStyle(.white).clipShape(Capsule()).shadow(radius: 10)
        }
        .sheet(isPresented: $showAddExpense) { NavigationStack { AddExpenseView().environmentObject(store) } }
    }
}
#Preview { AddExpenseFloatingButton().environmentObject(VehicleStore()) }
