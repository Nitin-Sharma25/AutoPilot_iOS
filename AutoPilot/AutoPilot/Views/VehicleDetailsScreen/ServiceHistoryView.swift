import SwiftUI

struct ServiceHistoryView: View {
    @EnvironmentObject private var store: VehicleStore
    let vehicle: Vehicle
    @State private var showAddService = false
    private var records: [ServiceRecord] { store.services(for: vehicle) }
    private var total: Double { records.reduce(0) { $0 + $1.cost } }

    var body: some View {
        ZStack {
            backgroundBubbles()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Text("Service History").font(.title2.bold())
                        Spacer()
                        Button { showAddService = true } label: { Image(systemName: "plus").font(.title3).frame(width: 44, height: 44).background(.ultraThinMaterial).clipShape(Circle()) }
                    }
                    HStack(spacing: 14) {
                        Image(systemName: vehicle.type.iconName).font(.title2).foregroundStyle(.blue).frame(width: 54, height: 54).background(.blue.opacity(0.12)).clipShape(Circle())
                        VStack(alignment: .leading, spacing: 4) {
                            Text(vehicle.model).font(.headline)
                            Text(vehicle.name).foregroundStyle(.secondary)
                            Text(vehicle.registration).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                    }.glassCard()
                    HStack(spacing: 12) {
                        SummaryCard(title: "Services", value: "\(records.count)", icon: "wrench.fill")
                        SummaryCard(title: "Total Spent", value: total.formatted(.currency(code: "INR").precision(.fractionLength(0))), icon: "indianrupeesign")
                    }
                    Text("Service Records").font(.title3.bold())
                    if records.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "wrench.and.screwdriver").font(.largeTitle).foregroundStyle(.secondary)
                            Text("No service records yet").font(.headline)
                            Text("Log a service to keep maintenance history for this vehicle.").font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                        }.frame(maxWidth: .infinity).padding(24).glassCard()
                    } else {
                        ForEach(records) { service in
                            HStack(spacing: 14) {
                                Image(systemName: "wrench.and.screwdriver.fill").foregroundStyle(.blue).frame(width: 44, height: 44).background(.blue.opacity(0.12)).clipShape(Circle())
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(service.type).font(.headline)
                                    Text(service.date.formatted(date: .abbreviated, time: .omitted)).font(.subheadline).foregroundStyle(.secondary)
                                    if !service.workshop.isEmpty { Text(service.workshop).font(.caption).foregroundStyle(.secondary) }
                                    Text("\(service.odometerKM.formatted()) km").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(service.cost.formatted(.currency(code: "INR").precision(.fractionLength(0)))).font(.headline)
                            }.glassCard()
                        }
                    }
                    Button { showAddService = true } label: { Label("Log Service", systemImage: "plus").fontWeight(.semibold).foregroundStyle(.white).frame(maxWidth: .infinity).padding().background(LinearGradient(colors: [.blue, .indigo], startPoint: .leading, endPoint: .trailing)).clipShape(RoundedRectangle(cornerRadius: 20)) }
                }.padding()
            }
        }
        .sheet(isPresented: $showAddService) { NavigationStack { AddServiceView(vehicle: vehicle).environmentObject(store) } }
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let icon: String
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon).foregroundStyle(.blue)
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.title3.bold())
        }.glassCard().frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    NavigationStack { ServiceHistoryView(vehicle: Vehicle(name: "Honda", model: "City", registration: "GJ01AB1234", type: .car)).environmentObject(VehicleStore()) }
}
