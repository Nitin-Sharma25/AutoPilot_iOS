import Foundation
import SwiftUI

enum VehicleType: String, CaseIterable, Codable, Identifiable {
    case motorcycle = "Motorcycle"
    case car = "Car"
    case scooter = "Scooter"
    var id: String { rawValue }
    var iconName: String {
        switch self { case .motorcycle: return "motorcycle.fill"; case .car: return "car.fill"; case .scooter: return "scooter" }
    }
    var suggestedBrands: [String] {
        switch self {
        case .motorcycle: return ["Royal Enfield", "Honda", "Yamaha", "KTM", "BMW", "TVS", "Bajaj", "Suzuki", "Other"]
        case .car: return ["Maruti Suzuki", "Hyundai", "Tata", "Honda", "Toyota", "BMW", "Mercedes-Benz", "Kia", "Mahindra", "Other"]
        case .scooter: return ["Honda", "TVS", "Suzuki", "Yamaha", "Ather", "Ola Electric", "Bajaj", "Other"]
        }
    }
    var suggestedModels: [String] {
        switch self {
        case .motorcycle: return ["Classic 350", "Hunter 350", "Meteor 350", "Himalayan", "Activa not applicable", "R15", "Duke 390", "Other"]
        case .car: return ["Swift", "Baleno", "Creta", "Nexon", "City", "M3", "Fortuner", "Thar", "Other"]
        case .scooter: return ["Activa", "Jupiter", "Access 125", "Fascino", "iQube", "Chetak", "Other"]
        }
    }
}

struct Vehicle: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var model: String
    var registration: String
    var healthScore: Int
    var imageName: String
    var type: VehicleType
    var year: Int
    var odometerKM: Int
    var fuelType: String
    var purchaseDate: Date
    var photoData: Data?

    init(id: UUID = UUID(), name: String, model: String, registration: String, healthScore: Int = 100, imageName: String = "car.fill", type: VehicleType = .car, year: Int = Calendar.current.component(.year, from: Date()), odometerKM: Int = 0, fuelType: String = "Petrol", purchaseDate: Date = Date(), photoData: Data? = nil) {
        self.id = id; self.name = name; self.model = model; self.registration = registration
        self.healthScore = healthScore; self.imageName = imageName; self.type = type; self.year = year
        self.odometerKM = odometerKM; self.fuelType = fuelType; self.purchaseDate = purchaseDate; self.photoData = photoData
    }
    var displayName: String { "\(name) \(model)".trimmingCharacters(in: .whitespaces) }
}

struct ExpenseRecord: Identifiable, Codable {
    var id = UUID()
    var vehicleID: UUID
    var title: String
    var category: String
    var amount: Double
    var date: Date
    var notes: String
}

struct ServiceRecord: Identifiable, Codable {
    var id = UUID()
    var vehicleID: UUID
    var type: String
    var workshop: String
    var cost: Double
    var date: Date
    var odometerKM: Int
    var notes: String
}

struct VehicleReminder: Identifiable, Codable {
    var id = UUID()
    var vehicleID: UUID
    var title: String
    var date: Date
    var notes: String
}

struct VehicleDocument: Identifiable, Codable {
    var id = UUID()
    var vehicleID: UUID
    var title: String
    var fileName: String
    var addedDate: Date
    var filePath: String
}

@MainActor
final class VehicleStore: ObservableObject {
    @Published private(set) var vehicles: [Vehicle] = [] { didSet { persist(vehicles, key: "autopilot.vehicles") } }
    @Published var expenses: [ExpenseRecord] = [] { didSet { persist(expenses, key: "autopilot.expenses") } }
    @Published var services: [ServiceRecord] = [] { didSet { persist(services, key: "autopilot.services") } }
    @Published var documents: [VehicleDocument] = [] { didSet { persist(documents, key: "autopilot.documents") } }
    @Published var reminders: [VehicleReminder] = [] { didSet { persist(reminders, key: "autopilot.reminders") } }
    @Published var selectedVehicleID: UUID? = nil { didSet { UserDefaults.standard.set(selectedVehicleID?.uuidString, forKey: "autopilot.selectedVehicleID") } }

    init() {
        vehicles = load([Vehicle].self, key: "autopilot.vehicles") ?? []
        expenses = load([ExpenseRecord].self, key: "autopilot.expenses") ?? []
        services = load([ServiceRecord].self, key: "autopilot.services") ?? []
        documents = load([VehicleDocument].self, key: "autopilot.documents") ?? []
        reminders = load([VehicleReminder].self, key: "autopilot.reminders") ?? []
        if let raw = UserDefaults.standard.string(forKey: "autopilot.selectedVehicleID"), let id = UUID(uuidString: raw) { selectedVehicleID = id }
        if selectedVehicleID == nil { selectedVehicleID = vehicles.first?.id }
    }
    var selectedVehicle: Vehicle? { vehicles.first(where: { $0.id == selectedVehicleID }) ?? vehicles.first }
    func addVehicle(_ vehicle: Vehicle) { vehicles.append(vehicle); selectedVehicleID = vehicle.id }
    func updateVehicle(_ vehicle: Vehicle) { guard let index = vehicles.firstIndex(where: { $0.id == vehicle.id }) else { return }; vehicles[index] = vehicle }
    func select(_ vehicle: Vehicle) { selectedVehicleID = vehicle.id }
    func addExpense(_ expense: ExpenseRecord) { expenses.insert(expense, at: 0) }
    func addService(_ service: ServiceRecord) { services.insert(service, at: 0) }
    func addDocument(_ document: VehicleDocument) { documents.insert(document, at: 0) }
    func addReminder(_ reminder: VehicleReminder) { reminders.append(reminder); reminders.sort { $0.date < $1.date } }
    func deleteReminder(_ reminder: VehicleReminder) { reminders.removeAll { $0.id == reminder.id } }
    func reminders(for vehicle: Vehicle) -> [VehicleReminder] { reminders.filter { $0.vehicleID == vehicle.id }.sorted { $0.date < $1.date } }
    func documents(for vehicle: Vehicle) -> [VehicleDocument] { documents.filter { $0.vehicleID == vehicle.id }.sorted { $0.addedDate > $1.addedDate } }
    func expenses(for vehicle: Vehicle) -> [ExpenseRecord] { expenses.filter { $0.vehicleID == vehicle.id }.sorted { $0.date > $1.date } }
    func services(for vehicle: Vehicle) -> [ServiceRecord] { services.filter { $0.vehicleID == vehicle.id }.sorted { $0.date > $1.date } }
    private func persist<T: Encodable>(_ value: T, key: String) { guard let data = try? JSONEncoder().encode(value) else { return }; UserDefaults.standard.set(data, forKey: key) }
    private func load<T: Decodable>(_ type: T.Type, key: String) -> T? { guard let data = UserDefaults.standard.data(forKey: key) else { return nil }; return try? JSONDecoder().decode(type, from: data) }
}
