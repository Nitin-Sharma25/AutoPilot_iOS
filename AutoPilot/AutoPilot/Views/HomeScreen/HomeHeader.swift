import SwiftUI

struct HomeHeader: View {
    @EnvironmentObject private var store: VehicleStore
    @State private var showReminders = false
    @State private var showProfile = false
    @State private var showNoVehicle = false
    @AppStorage("autopilot.profile.name") private var profileName = ""
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting).font(.subheadline).foregroundStyle(.secondary)
                Text("AutoPilot").font(.largeTitle.bold())
                Text("Your vehicle, always in shape.").foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                if store.selectedVehicle != nil { showReminders = true } else { showNoVehicle = true }
            } label: {
                Image(systemName: "bell").font(.title3).frame(width: 44, height: 44).background(.ultraThinMaterial).clipShape(Circle())
            }
            Button { showProfile = true } label: {
                Circle().fill(.blue.opacity(0.12)).frame(width: 44, height: 44).overlay { Text(profileName.isEmpty ? "P" : String(profileName.prefix(1)).uppercased()).font(.headline).foregroundStyle(.blue) }
            }
        }
        .sheet(isPresented: $showReminders) {
            if let vehicle = store.selectedVehicle { NavigationStack { RemindersView(vehicle: vehicle).environmentObject(store) } }
        }
        .sheet(isPresented: $showProfile) { NavigationStack { ProfileView().environmentObject(store) } }
        .alert("Add a vehicle first", isPresented: $showNoVehicle) { Button("OK", role: .cancel) {} } message: { Text("Add a vehicle in Garage before creating reminders.") }
    }
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning 👋" }
        if hour < 17 { return "Good afternoon 👋" }
        return "Good evening 👋"
    }
}
#Preview { HomeHeader().environmentObject(VehicleStore()) }
