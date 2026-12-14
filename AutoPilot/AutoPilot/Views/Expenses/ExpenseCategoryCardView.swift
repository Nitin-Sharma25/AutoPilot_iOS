import SwiftUI

struct ExpenseCategoryGridView: View {
    @EnvironmentObject private var store: VehicleStore
    let vehicle: Vehicle
    private let categories: [(String, String, Color)] = [("fuelpump.fill", "Fuel", .green), ("wrench.and.screwdriver.fill", "Service", .blue), ("shield.fill", "Insurance", .purple), ("bag.fill", "Accessories", .indigo), ("parkingsign.circle.fill", "Parking", .orange), ("ellipsis", "Other", .gray)]
    var body: some View {
        VStack(spacing: 12) {
            ForEach(categories.indices, id: \.self) { index in
                let item = categories[index]
                let total = store.expenses(for: vehicle).filter { $0.category == item.1 }.reduce(0) { $0 + $1.amount }
                ExpenseCategoryCardView(icon: item.0, title: item.1, amount: total.formatted(.currency(code: "INR").precision(.fractionLength(0))), color: item.2)
            }
        }.glassCard()
    }
}

struct ExpenseCategoryCardView: View {
    let icon: String
    let title: String
    let amount: String
    let color: Color
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.title2).foregroundStyle(color).frame(width: 44, height: 44).background(color.opacity(0.12)).clipShape(Circle())
            Text(title).font(.subheadline.weight(.medium))
            Spacer()
            Text(amount).font(.headline)
        }.padding(12).background(.white.opacity(0.2)).clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
#Preview { ExpenseCategoryGridView(vehicle: Vehicle(name: "Honda", model: "City", registration: "GJ01AB1234")).environmentObject(VehicleStore()) }
