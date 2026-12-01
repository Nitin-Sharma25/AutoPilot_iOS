import SwiftUI

struct ProfileCardView: View {
    @EnvironmentObject private var store: VehicleStore
    @AppStorage("autopilot.profile.name") private var name = ""
    @AppStorage("autopilot.profile.email") private var email = ""
    var body: some View {
        HStack(spacing: 16) {
            ZStack { Circle().fill(.blue.opacity(0.12)).frame(width: 58, height: 58); Image(systemName: "person.fill").font(.title2).foregroundStyle(.blue) }
            VStack(alignment: .leading, spacing: 5) {
                Text(name.isEmpty ? "Your Profile" : name).font(.headline)
                Text(email.isEmpty ? "Add your email in Profile" : email).font(.subheadline).foregroundStyle(.secondary)
                HStack(spacing: 5) { Image(systemName: "car.fill").font(.caption); Text("\(store.vehicles.count) Vehicle\(store.vehicles.count == 1 ? "" : "s")").font(.caption) }.foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundStyle(.gray)
        }.glassCard()
    }
}
#Preview { ProfileCardView().environmentObject(VehicleStore()).padding() }
