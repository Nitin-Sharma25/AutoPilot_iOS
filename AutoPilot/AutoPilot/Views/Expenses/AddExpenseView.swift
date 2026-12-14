import SwiftUI

struct AddExpenseView: View {
    @EnvironmentObject private var store: VehicleStore
    @Environment(\.dismiss) private var dismiss
    let vehicle: Vehicle?
    @State private var title = ""
    @State private var category = "Fuel"
    @State private var amount = ""
    @State private var date = Date()
    @State private var notes = ""
    @State private var showValidation = false
    private let categories = ["Fuel", "Service", "Insurance", "Accessories", "Parking", "Other"]

    init(vehicle: Vehicle? = nil) { self.vehicle = vehicle }
    var body: some View {
        ZStack {
            backgroundBubbles()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack { Text("Add Expense").font(.title2.bold()); Spacer(); Button { dismiss() } label: { Image(systemName: "xmark").frame(width: 42, height: 42).background(.ultraThinMaterial).clipShape(Circle()) } }
                    if let current = currentVehicle {
                        HStack { Image(systemName: current.type.iconName).foregroundStyle(.blue); VStack(alignment: .leading) { Text(current.displayName).font(.headline); Text(current.registration).font(.caption).foregroundStyle(.secondary) }; Spacer() }.glassCard()
                    } else {
                        Text("Add a vehicle in Garage before logging an expense.").foregroundStyle(.secondary).glassCard()
                    }
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Expense Details").font(.headline)
                        TextField("Expense title (e.g. Fuel refill)", text: $title).padding().background(.white.opacity(0.25)).clipShape(RoundedRectangle(cornerRadius: 14))
                        Picker("Category", selection: $category) { ForEach(categories, id: \.self) { Text($0).tag($0) } }.pickerStyle(.menu).frame(maxWidth: .infinity, alignment: .leading).padding().background(.white.opacity(0.25)).clipShape(RoundedRectangle(cornerRadius: 14))
                        TextField("Amount (₹)", text: $amount).keyboardType(.decimalPad).padding().background(.white.opacity(0.25)).clipShape(RoundedRectangle(cornerRadius: 14))
                        DatePicker("Date", selection: $date, displayedComponents: .date)
                        TextField("Notes (optional)", text: $notes, axis: .vertical).lineLimit(3...5).padding().background(.white.opacity(0.25)).clipShape(RoundedRectangle(cornerRadius: 14))
                    }.glassCard()
                    if showValidation { Text("Enter an expense title and a valid amount.").font(.footnote).foregroundStyle(.red) }
                    Button {
                        guard let current = currentVehicle, !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, let value = Double(amount), value > 0 else { showValidation = true; return }
                        store.addExpense(ExpenseRecord(vehicleID: current.id, title: title, category: category, amount: value, date: date, notes: notes))
                        dismiss()
                    } label: { Text("Save Expense").font(.headline).foregroundStyle(.white).frame(maxWidth: .infinity).padding().background(LinearGradient(colors: [.blue, .cyan], startPoint: .leading, endPoint: .trailing)).clipShape(RoundedRectangle(cornerRadius: 20)) }.disabled(currentVehicle == nil)
                }.padding()
            }
        }.navigationBarHidden(true)
    }
    private var currentVehicle: Vehicle? { vehicle ?? store.selectedVehicle }
}
