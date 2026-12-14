import SwiftUI

struct AddExpenseButtonView: View {
    @EnvironmentObject private var store: VehicleStore
    @State private var showAddExpense = false
    var body: some View {
        Button { showAddExpense = true } label: {
            Label("Add Expense", systemImage: "plus").fontWeight(.semibold).frame(maxWidth: .infinity).padding()
        }
        .buttonStyle(.borderedProminent)
        .sheet(isPresented: $showAddExpense) { NavigationStack { AddExpenseView().environmentObject(store) } }
    }
}
#Preview { AddExpenseButtonView().environmentObject(VehicleStore()) }
