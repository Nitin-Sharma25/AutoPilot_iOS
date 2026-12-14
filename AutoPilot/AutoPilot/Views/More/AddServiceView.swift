import SwiftUI

struct AddServiceView: View {
    let vehicle: Vehicle
    @EnvironmentObject private var store: VehicleStore
    @Environment(\.dismiss) private var dismiss
    @State private var serviceType = ""
    @State private var workshop = ""
    @State private var cost = ""
    @State private var mileage = ""
    @State private var notes = ""
    @State private var serviceDate = Date()
    @State private var showValidation = false

    var body: some View {
        ZStack {
            backgroundBubbles()
            ScrollView {
                VStack(spacing: 20) {
                    HStack { Text("Add Service").font(.title2.bold()); Spacer(); Button { dismiss() } label: { Image(systemName: "xmark").frame(width: 42, height: 42).background(.ultraThinMaterial).clipShape(Circle()) } }
                    HStack { Image(systemName: vehicle.type.iconName).foregroundStyle(.blue); VStack(alignment: .leading) { Text(vehicle.displayName).font(.headline); Text(vehicle.registration).font(.caption).foregroundStyle(.secondary) }; Spacer() }.glassCard()
                    VStack(spacing: 16) {
                        serviceInput("Service Type", icon: "wrench.and.screwdriver.fill", text: $serviceType)
                        serviceInput("Workshop (optional)", icon: "building.2.fill", text: $workshop)
                        serviceInput("Cost (₹)", icon: "indianrupeesign", text: $cost).keyboardType(.decimalPad)
                        serviceInput("Odometer (km)", icon: "speedometer", text: $mileage).keyboardType(.numberPad)
                        DatePicker("Service Date", selection: $serviceDate, displayedComponents: .date)
                    }.glassCard()
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Notes (optional)").font(.headline)
                        TextEditor(text: $notes).frame(height: 110).scrollContentBackground(.hidden).padding(8).background(.white.opacity(0.25)).clipShape(RoundedRectangle(cornerRadius: 15))
                    }.glassCard()
                    if showValidation { Text("Enter a service type and a valid cost.").font(.footnote).foregroundStyle(.red) }
                    Button {
                        guard !serviceType.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, let amount = Double(cost), amount >= 0 else { showValidation = true; return }
                        store.addService(ServiceRecord(vehicleID: vehicle.id, type: serviceType, workshop: workshop, cost: amount, date: serviceDate, odometerKM: Int(mileage) ?? vehicle.odometerKM, notes: notes))
                        dismiss()
                    } label: { Text("Save Service").font(.headline).foregroundStyle(.white).frame(maxWidth: .infinity).padding().background(LinearGradient(colors: [.blue, .indigo], startPoint: .leading, endPoint: .trailing)).clipShape(RoundedRectangle(cornerRadius: 20)) }
                }.padding()
            }
        }.navigationBarHidden(true)
    }

    private func serviceInput(_ title: String, icon: String, text: Binding<String>) -> some View {
        HStack(spacing: 12) { Image(systemName: icon).foregroundStyle(.blue).frame(width: 22); TextField(title, text: text) }.padding().background(.white.opacity(0.25)).clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
