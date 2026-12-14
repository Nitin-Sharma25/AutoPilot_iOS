import SwiftUI
import UIKit
import PhotosUI

struct VehicleDetails: View {
    let vehicleType: VehicleType
    @EnvironmentObject private var store: VehicleStore
    @Environment(\.dismiss) private var dismiss
    @State private var brand = ""
    @State private var model = ""
    @State private var year = Calendar.current.component(.year, from: Date())
    @State private var registrationNumber = ""
    @State private var odometer = ""
    @State private var fuelType = "Petrol"
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var savedVehicle: Vehicle?
    @State private var showValidation = false
    @State private var navigateToSuccess = false

    private let years = Array(1980...(Calendar.current.component(.year, from: Date()) + 1)).reversed()
    private let fuelTypes = ["Petrol", "Diesel", "Electric", "Hybrid", "CNG"]

    var body: some View {
        ZStack {
            backgroundBubbles()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    HStack {
                        Image(systemName: vehicleType.iconName).font(.title2).foregroundStyle(.blue)
                            .frame(width: 48, height: 48).background(.ultraThinMaterial).clipShape(Circle())
                        Spacer()
                        Text("Step 2 of 2").font(.subheadline.weight(.semibold)).foregroundStyle(.blue)
                            .padding(.horizontal, 16).padding(.vertical, 10).background(.ultraThinMaterial).clipShape(Capsule())
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Tell us about").font(.largeTitle.bold())
                        Text("your \(vehicleType.rawValue.lowercased())").font(.largeTitle.bold()).foregroundStyle(.blue)
                        Text("Enter the details you want to track in AutoPilot.").foregroundStyle(.secondary)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Vehicle Type").font(.headline)
                        HStack { Image(systemName: vehicleType.iconName).foregroundStyle(.blue); Text(vehicleType.rawValue); Spacer(); Text("Selected in Step 1").font(.caption).foregroundStyle(.secondary) }
                            .padding().background(.ultraThinMaterial).clipShape(RoundedRectangle(cornerRadius: 18))
                    }
                    inputField("Brand", placeholder: "e.g. Royal Enfield, Honda, BMW", text: $brand, capitalization: .words)
                    inputField("Model", placeholder: "e.g. Classic 350, City, Activa", text: $model, capitalization: .words)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Year").font(.headline)
                        Picker("Year", selection: $year) { ForEach(years, id: \.self) { Text(String($0)).tag($0) } }
                            .pickerStyle(.menu).frame(maxWidth: .infinity, alignment: .leading).padding()
                            .background(.ultraThinMaterial).clipShape(RoundedRectangle(cornerRadius: 18))
                    }
                    inputField("Registration Number", placeholder: "e.g. GJ 01 AB 1234", text: $registrationNumber, capitalization: .characters)
                    inputField("Current Odometer (km)", placeholder: "e.g. 12500", text: $odometer, capitalization: .never, keyboard: .numberPad)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Fuel Type").font(.headline)
                        Picker("Fuel Type", selection: $fuelType) { ForEach(fuelTypes, id: \.self) { Text($0).tag($0) } }
                            .pickerStyle(.menu).frame(maxWidth: .infinity, alignment: .leading).padding()
                            .background(.ultraThinMaterial).clipShape(RoundedRectangle(cornerRadius: 18))
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Vehicle Photo (Optional)").font(.headline)
                        PhotosPicker(selection: $selectedPhoto, matching: .images) {
                            HStack(spacing: 12) {
                                if let photoData, let uiImage = UIImage(data: photoData) {
                                    Image(uiImage: uiImage).resizable().scaledToFill().frame(width: 72, height: 58).clipShape(RoundedRectangle(cornerRadius: 12))
                                } else { Image(systemName: "camera.fill").font(.title2).foregroundStyle(.blue).frame(width: 72, height: 58).background(.blue.opacity(0.1)).clipShape(RoundedRectangle(cornerRadius: 12)) }
                                VStack(alignment: .leading, spacing: 4) { Text(photoData == nil ? "Choose a vehicle photo" : "Photo selected").font(.subheadline.weight(.semibold)); Text("Optional — you can skip this").font(.caption).foregroundStyle(.secondary) }
                                Spacer(); Image(systemName: "chevron.right").foregroundStyle(.secondary)
                            }.padding().background(.ultraThinMaterial).clipShape(RoundedRectangle(cornerRadius: 18))
                        }
                        .onChange(of: selectedPhoto) { item in
                            Task {
                                guard let data = try? await item?.loadTransferable(type: Data.self) else { return }
                                if let image = UIImage(data: data) {
                                    photoData = image.jpegData(compressionQuality: 0.65)
                                }
                            }
                        }
                    }
                    if showValidation { Text("Please enter both the brand and model.").font(.footnote).foregroundStyle(.red) }
                    Button {
                        let cleanBrand = brand.trimmingCharacters(in: .whitespacesAndNewlines)
                        let cleanModel = model.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !cleanBrand.isEmpty, !cleanModel.isEmpty else { showValidation = true; return }
                        let vehicle = Vehicle(name: cleanBrand, model: cleanModel, registration: registrationNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Not provided" : registrationNumber.uppercased(), healthScore: 100, imageName: vehicleType.iconName, type: vehicleType, year: year, odometerKM: Int(odometer) ?? 0, fuelType: fuelType, photoData: photoData)
                        store.addVehicle(vehicle)
                        savedVehicle = vehicle
                        navigateToSuccess = true
                    } label: {
                        HStack { Text("Add Vehicle").fontWeight(.bold); Spacer(); Image(systemName: "arrow.right") }
                            .foregroundStyle(.white).padding().background(LinearGradient(colors: [.blue, .cyan], startPoint: .leading, endPoint: .trailing)).clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                    NavigationLink(isActive: $navigateToSuccess) {
                        if let savedVehicle { VehicleAdded(vehicle: savedVehicle) }
                    } label: { EmptyView() }.hidden()
                }.padding()
            }
        }
        .navigationBarBackButtonHidden(false)
    }

    private func inputField(_ title: String, placeholder: String, text: Binding<String>, capitalization: TextInputAutocapitalization, keyboard: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline)
            TextField(placeholder, text: text).textInputAutocapitalization(capitalization).keyboardType(keyboard)
                .padding().background(.ultraThinMaterial).clipShape(RoundedRectangle(cornerRadius: 18))
        }
    }
}

#Preview {
    NavigationStack { VehicleDetails(vehicleType: .motorcycle).environmentObject(VehicleStore()) }
}
