import Foundation
import SwiftUI
import Combine
import FirebaseAuth
import FirebaseFirestore
import UserNotifications

// MARK: - Vehicle Type

enum VehicleType: String, CaseIterable, Codable, Identifiable {

    case motorcycle = "Motorcycle"
    case car = "Car"
    case scooter = "Scooter"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .motorcycle:
            return "motorcycle.fill"
        case .car:
            return "car.fill"
        case .scooter:
            return "scooter"
        }
    }

    var suggestedBrands: [String] {
        switch self {
        case .motorcycle:
            return [
                "Royal Enfield", "Honda", "Yamaha",
                "KTM", "BMW", "TVS", "Bajaj",
                "Suzuki", "Other"
            ]

        case .car:
            return [
                "Maruti Suzuki", "Hyundai", "Tata",
                "Honda", "Toyota", "BMW", "Mercedes-Benz",
                "Kia", "Mahindra", "Other"
            ]

        case .scooter:
            return [
                "Honda", "TVS", "Suzuki", "Yamaha",
                "Ather", "Ola Electric", "Bajaj", "Other"
            ]
        }
    }

    var suggestedModels: [String] {
        switch self {
        case .motorcycle:
            return [
                "Classic 350", "Hunter 350",
                "Meteor 350", "Himalayan",
                "R15", "Duke 390", "Other"
            ]

        case .car:
            return [
                "Swift", "Baleno", "Creta", "Nexon",
                "City", "M3", "Fortuner", "Thar", "Other"
            ]

        case .scooter:
            return [
                "Activa", "Jupiter", "Access 125",
                "Fascino", "iQube", "Chetak", "Other"
            ]
        }
    }
}

// MARK: - Vehicle Model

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

    init(
        id: UUID = UUID(),
        name: String,
        model: String,
        registration: String,
        healthScore: Int = 100,
        imageName: String = "car.fill",
        type: VehicleType = .car,
        year: Int = Calendar.current.component(
            .year,
            from: Date()
        ),
        odometerKM: Int = 0,
        fuelType: String = "Petrol",
        purchaseDate: Date = Date(),
        photoData: Data? = nil
    ) {
        self.id = id
        self.name = name
        self.model = model
        self.registration = registration
        self.healthScore = healthScore
        self.imageName = imageName
        self.type = type
        self.year = year
        self.odometerKM = odometerKM
        self.fuelType = fuelType
        self.purchaseDate = purchaseDate
        self.photoData = photoData
    }

    var displayName: String {
        "\(name) \(model)"
            .trimmingCharacters(in: .whitespaces)
    }
}

// MARK: - Expense Model

struct ExpenseRecord: Identifiable, Codable {

    var id = UUID()
    var vehicleID: UUID
    var title: String
    var category: String
    var amount: Double
    var date: Date
    var notes: String
}

// MARK: - Service Model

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

// MARK: - Reminder Model

struct VehicleReminder: Identifiable, Codable {

    var id = UUID()
    var vehicleID: UUID
    var title: String
    var date: Date
    var notes: String
}

// MARK: - Document Model

struct VehicleDocument: Identifiable, Codable {

    var id = UUID()
    var vehicleID: UUID
    var title: String
    var fileName: String
    var addedDate: Date
    var filePath: String
}

// MARK: - Vehicle Operation Errors

enum VehicleOperationError: LocalizedError {

    case unavailable
    case photoTooLarge
    case tooManyRecords

    var errorDescription: String? {
        switch self {

        case .unavailable:
            return "Vehicle is unavailable. Please sign in and try again."

        case .photoTooLarge:
            return "The vehicle photo is too large."

        case .tooManyRecords:
            return "This vehicle has too many associated records to delete in one operation."
        }
    }
}

// MARK: - Vehicle Store

@MainActor
final class VehicleStore: ObservableObject {

    // MARK: Published Data

    @Published private(set) var vehicles: [Vehicle] = [] {
        didSet {
            syncChanges(
                oldValue,
                vehicles,
                collection: "vehicles"
            )
        }
    }

    @Published var expenses: [ExpenseRecord] = [] {
        didSet {
            syncChanges(
                oldValue,
                expenses,
                collection: "expenses"
            )
        }
    }

    @Published var services: [ServiceRecord] = [] {
        didSet {
            syncChanges(
                oldValue,
                services,
                collection: "services"
            )
        }
    }

    @Published var documents: [VehicleDocument] = [] {
        didSet {
            syncChanges(
                oldValue,
                documents,
                collection: "documents"
            )
        }
    }

    @Published var reminders: [VehicleReminder] = [] {
        didSet {
            syncChanges(
                oldValue,
                reminders,
                collection: "reminders"
            )
        }
    }

    // MARK: Selected Vehicle

    @Published var selectedVehicleID: UUID? = nil {
        didSet {

            guard !isApplyingSnapshot,
                  let uid = currentUserID,
                  Auth.auth().currentUser?.uid == uid
            else {
                return
            }

            UserDefaults.standard.set(
                selectedVehicleID?.uuidString,
                forKey: "autopilot.\(uid).selectedVehicleID"
            )
        }
    }

    // MARK: Authentication and Loading States

    @Published private(set) var currentUserID: String?
    @Published private(set) var isLoading = false
    @Published private(set) var syncError: String?

    // MARK: Firebase Properties

    private var db: Firestore {
        Firestore.firestore()
    }

    private var authListener:
        AuthStateDidChangeListenerHandle?

    private var listeners: [ListenerRegistration] = []

    private var isApplyingSnapshot = false
    private var sessionID = UUID()

    private var loadedCollections: Set<String> = []

    private let requiredCollections: Set<String> = [
        "vehicles",
        "expenses",
        "services",
        "documents",
        "reminders"
    ]

    // MARK: Initialization

    init() {}

    // MARK: Start Authentication Monitoring

    func start() {

        guard authListener == nil else {
            return
        }

        switchUser(
            to: Auth.auth().currentUser?.uid
        )

        authListener = Auth.auth()
            .addStateDidChangeListener {
                [weak self] _, _ in

                DispatchQueue.main.async {
                    self?.switchUser(
                        to: Auth.auth().currentUser?.uid
                    )
                }
            }
    }

    // MARK: Switch Authenticated User

    private func switchUser(to uid: String?) {

        guard currentUserID != uid else {
            return
        }

        sessionID = UUID()

        removeListeners()

        isApplyingSnapshot = true

        currentUserID = nil

        vehicles = []
        expenses = []
        services = []
        documents = []
        reminders = []

        selectedVehicleID = nil

        loadedCollections.removeAll()

        syncError = nil
        isLoading = false

        currentUserID = uid

        // Restore user-specific vehicle selection

        if let uid,
           let raw = UserDefaults.standard.string(
            forKey: "autopilot.\(uid).selectedVehicleID"
           ) {

            selectedVehicleID = UUID(uuidString: raw)
        }

        isApplyingSnapshot = false

        guard let uid else {
            return
        }

        isLoading = true

        startListeners(uid: uid)
    }

    // MARK: Firestore Collection Reference

    private func collection(
        _ name: String,
        uid: String
    ) -> CollectionReference {

        db.collection("users")
            .document(uid)
            .collection(name)
    }

    // MARK: Firestore Listeners

    private func startListeners(uid: String) {

        // Vehicles

        listen(
            Vehicle.self,
            collectionName: "vehicles",
            uid: uid
        ) { [weak self] records in

            guard let self else { return }

            self.vehicles = records.sorted {
                $0.displayName < $1.displayName
            }

            if let selected = self.selectedVehicleID,
               self.vehicles.contains(where: {
                   $0.id == selected
               }) {
                return
            }

            self.selectedVehicleID =
                self.vehicles.first?.id
        }

        // Expenses

        listen(
            ExpenseRecord.self,
            collectionName: "expenses",
            uid: uid
        ) { [weak self] records in

            self?.expenses = records.sorted {
                $0.date > $1.date
            }
        }

        // Services

        listen(
            ServiceRecord.self,
            collectionName: "services",
            uid: uid
        ) { [weak self] records in

            self?.services = records.sorted {
                $0.date > $1.date
            }
        }

        // Documents

        listen(
            VehicleDocument.self,
            collectionName: "documents",
            uid: uid
        ) { [weak self] records in

            self?.documents = records.sorted {
                $0.addedDate > $1.addedDate
            }
        }

        // Reminders

        listen(
            VehicleReminder.self,
            collectionName: "reminders",
            uid: uid
        ) { [weak self] records in

            self?.reminders = records.sorted {
                $0.date < $1.date
            }
        }
    }

    // MARK: Generic Firestore Listener

    private func listen<T: Decodable>(
        _ type: T.Type,
        collectionName: String,
        uid: String,
        onUpdate: @escaping ([T]) -> Void
    ) {

        let activeSession = sessionID

        let listener = collection(
            collectionName,
            uid: uid
        )
        .addSnapshotListener { [weak self] snapshot, error in

            DispatchQueue.main.async {

                guard let self,
                      self.sessionID == activeSession,
                      self.currentUserID == uid,
                      Auth.auth().currentUser?.uid == uid
                else {
                    return
                }

                if let error {

                    self.reportError(
                        "Loading \(collectionName): \(error.localizedDescription)"
                    )

                    self.isLoading = false
                    return
                }

                guard let snapshot else { return }

                do {

                    let records = try snapshot.documents.map {
                        try $0.data(as: T.self)
                    }

                    self.isApplyingSnapshot = true

                    onUpdate(records)

                    self.isApplyingSnapshot = false

                    self.loadedCollections.insert(
                        collectionName
                    )

                    self.isLoading =
                        !self.requiredCollections.isSubset(
                            of: self.loadedCollections
                        )

                } catch {

                    self.reportError(
                        "Decoding \(collectionName): \(error.localizedDescription)"
                    )

                    self.isLoading = false
                }
            }
        }

        listeners.append(listener)
    }

    // MARK: Synchronize Changes With Firestore

    private func syncChanges<T: Codable & Identifiable>(
        _ oldRecords: [T],
        _ newRecords: [T],
        collection collectionName: String
    ) where T.ID == UUID {

        guard !isApplyingSnapshot else {
            return
        }

        guard let uid = currentUserID,
              Auth.auth().currentUser?.uid == uid
        else {

            reportError("No authenticated user.")
            return
        }

        let activeSession = sessionID

        let reference = collection(
            collectionName,
            uid: uid
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        let newIDs = Set(
            newRecords.map { $0.id }
        )

        // Delete Removed Records

        for record in oldRecords
        where !newIDs.contains(record.id) {

            reference
                .document(record.id.uuidString)
                .delete { [weak self] error in

                    DispatchQueue.main.async {

                        guard let self,
                              self.sessionID == activeSession,
                              self.currentUserID == uid
                        else {
                            return
                        }

                        if let error {
                            self.reportError(
                                error.localizedDescription
                            )
                        }
                    }
                }
        }

        // Save New or Updated Records

        for record in newRecords {

            if let previous = oldRecords.first(
                where: { $0.id == record.id }
            ),
               let oldData = try? encoder.encode(previous),
               let newData = try? encoder.encode(record),
               oldData == newData {

                continue
            }

            do {

                try reference
                    .document(record.id.uuidString)
                    .setData(from: record) {
                        [weak self] error in

                        DispatchQueue.main.async {

                            guard let self,
                                  self.sessionID == activeSession,
                                  self.currentUserID == uid
                            else {
                                return
                            }

                            if let error {

                                self.reportError(
                                    error.localizedDescription
                                )

                            } else {

                                print(
                                    "Firestore saved: \(collectionName)"
                                )
                            }
                        }
                    }

            } catch {

                reportError(
                    error.localizedDescription
                )
            }
        }
    }

    // MARK: Selected Vehicle

    var selectedVehicle: Vehicle? {

        vehicles.first {
            $0.id == selectedVehicleID
        } ?? vehicles.first
    }

    // MARK: Authentication Validation

    private var canModifyData: Bool {

        guard let uid = currentUserID else {
            return false
        }

        return Auth.auth().currentUser?.uid == uid
    }

    // MARK: Add Vehicle

    func addVehicle(_ vehicle: Vehicle) {

        guard canModifyData else {

            reportError(
                "Please sign in before adding a vehicle."
            )

            return
        }

        if let photoData = vehicle.photoData,
           photoData.count > 700_000 {

            reportError(
                "Vehicle photo is too large."
            )

            return
        }

        vehicles.append(vehicle)

        selectedVehicleID = vehicle.id
    }

    // MARK: Update Vehicle

    func updateVehicle(_ vehicle: Vehicle) {

        guard canModifyData else {
            return
        }

        guard let index = vehicles.firstIndex(
            where: { $0.id == vehicle.id }
        ) else {
            return
        }

        if let photoData = vehicle.photoData,
           photoData.count > 700_000 {

            reportError("Vehicle photo is too large.")
            return
        }

        vehicles[index] = vehicle
    }

    // MARK: Save Vehicle Edits to Firebase

    func saveVehicleEdits(_ vehicle: Vehicle) async throws {

        guard canModifyData,
              let uid = currentUserID,
              vehicles.contains(where: {
                  $0.id == vehicle.id
              })
        else {
            throw VehicleOperationError.unavailable
        }

        if let photo = vehicle.photoData,
           photo.count > 700_000 {

            throw VehicleOperationError.photoTooLarge
        }

        let activeSession = sessionID

        let reference = collection(
            "vehicles",
            uid: uid
        )
        .document(vehicle.id.uuidString)

        try await withCheckedThrowingContinuation {
            (continuation: CheckedContinuation<Void, Error>) in

            do {

                try reference.setData(from: vehicle) { error in

                    if let error {

                        continuation.resume(throwing: error)

                    } else {

                        continuation.resume()
                    }
                }

            } catch {

                continuation.resume(throwing: error)
            }
        }

        guard sessionID == activeSession,
              canModifyData
        else {
            throw VehicleOperationError.unavailable
        }

        if let index = vehicles.firstIndex(
            where: { $0.id == vehicle.id }
        ) {

            isApplyingSnapshot = true

            vehicles[index] = vehicle

            isApplyingSnapshot = false
        }
    }

    // MARK: Delete Vehicle

    func deleteVehicle(_ vehicle: Vehicle) async throws {

        guard canModifyData,
              let uid = currentUserID,
              vehicles.contains(where: {
                  $0.id == vehicle.id
              })
        else {
            throw VehicleOperationError.unavailable
        }

        let activeSession = sessionID

        let batch = db.batch()

        var operationCount = 1
        var reminderIDs: [String] = []

        struct LinkedRecord: Decodable {
            let vehicleID: UUID
        }

        // Fetch associated records from Firestore

        let collectionNames = [
            "expenses",
            "services",
            "documents",
            "reminders"
        ]

        for name in collectionNames {

            let snapshot = try await collection(
                name,
                uid: uid
            )
            .getDocuments(source: .server)

            guard sessionID == activeSession,
                  canModifyData
            else {
                throw VehicleOperationError.unavailable
            }

            for document in snapshot.documents {

                let record = try document.data(
                    as: LinkedRecord.self
                )

                guard record.vehicleID == vehicle.id else {
                    continue
                }

                batch.deleteDocument(document.reference)

                operationCount += 1

                if name == "reminders" {
                    reminderIDs.append(
                        document.documentID
                    )
                }
            }
        }

        guard operationCount <= 500 else {
            throw VehicleOperationError.tooManyRecords
        }

        guard sessionID == activeSession,
              canModifyData
        else {
            throw VehicleOperationError.unavailable
        }

        // Delete vehicle

        batch.deleteDocument(
            collection("vehicles", uid: uid)
                .document(vehicle.id.uuidString)
        )

        // Commit changes to Firebase

        try await batch.commit()

        // Cancel scheduled notifications

        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(
                withIdentifiers: reminderIDs
            )

        UNUserNotificationCenter.current()
            .removeDeliveredNotifications(
                withIdentifiers: reminderIDs
            )

        guard sessionID == activeSession,
              canModifyData
        else {
            return
        }

        // Update Local UI

        isApplyingSnapshot = true

        vehicles.removeAll {
            $0.id == vehicle.id
        }

        expenses.removeAll {
            $0.vehicleID == vehicle.id
        }

        services.removeAll {
            $0.vehicleID == vehicle.id
        }

        documents.removeAll {
            $0.vehicleID == vehicle.id
        }

        reminders.removeAll {
            $0.vehicleID == vehicle.id
        }

        isApplyingSnapshot = false

        // Select Another Vehicle

        if selectedVehicleID == vehicle.id ||
            !vehicles.contains(where: {
                $0.id == selectedVehicleID
            }) {

            selectedVehicleID = vehicles.first?.id
        }
    }

    // MARK: Select Vehicle

    func select(_ vehicle: Vehicle) {

        guard canModifyData else {
            return
        }

        selectedVehicleID = vehicle.id
    }

    // MARK: Expense Operations

    func addExpense(_ expense: ExpenseRecord) {

        guard canModifyData else { return }

        expenses.insert(expense, at: 0)
    }

    // MARK: Service Operations

    func addService(_ service: ServiceRecord) {

        guard canModifyData else { return }

        services.insert(service, at: 0)
    }

    // MARK: Document Operations

    func addDocument(_ document: VehicleDocument) {

        guard canModifyData else { return }

        documents.insert(document, at: 0)
    }

    // MARK: Reminder Operations

    func addReminder(_ reminder: VehicleReminder) {

        guard canModifyData else { return }

        reminders.append(reminder)

        reminders.sort {
            $0.date < $1.date
        }
    }

    func deleteReminder(_ reminder: VehicleReminder) {

        guard canModifyData else { return }

        reminders.removeAll {
            $0.id == reminder.id
        }
    }

    // MARK: Vehicle-Specific Reminders

    func reminders(
        for vehicle: Vehicle
    ) -> [VehicleReminder] {

        reminders
            .filter {
                $0.vehicleID == vehicle.id
            }
            .sorted {
                $0.date < $1.date
            }
    }

    // MARK: Vehicle-Specific Documents

    func documents(
        for vehicle: Vehicle
    ) -> [VehicleDocument] {

        documents
            .filter {
                $0.vehicleID == vehicle.id
            }
            .sorted {
                $0.addedDate > $1.addedDate
            }
    }

    // MARK: Vehicle-Specific Expenses

    func expenses(
        for vehicle: Vehicle
    ) -> [ExpenseRecord] {

        expenses
            .filter {
                $0.vehicleID == vehicle.id
            }
            .sorted {
                $0.date > $1.date
            }
    }

    // MARK: Vehicle-Specific Services

    func services(
        for vehicle: Vehicle
    ) -> [ServiceRecord] {

        services
            .filter {
                $0.vehicleID == vehicle.id
            }
            .sorted {
                $0.date > $1.date
            }
    }

    // MARK: Remove Firebase Listeners

    private func removeListeners() {

        listeners.forEach {
            $0.remove()
        }

        listeners.removeAll()
    }

    // MARK: Error Handling

    private func reportError(_ message: String) {

        syncError = message

        print(
            "AutoPilot Firestore Error: \(message)"
        )
    }

    func clearSyncError() {

        syncError = nil
    }
}
