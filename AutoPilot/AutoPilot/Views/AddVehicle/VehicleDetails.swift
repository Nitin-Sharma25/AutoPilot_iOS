import SwiftUI
import UIKit
import PhotosUI

// MARK: - Vehicle Onboarding Step 2

struct VehicleDetails: View {

    let vehicleType: VehicleType

    var onComplete: (() -> Void)? = nil

    @EnvironmentObject private var store: VehicleStore

    @Environment(\.dismiss) private var dismiss

    @FocusState private var isInputFocused: Bool

    // MARK: - States

    @State private var brand = ""
    @State private var model = ""

    @State private var year = Calendar.current.component(
        .year,
        from: Date()
    )

    @State private var registrationNumber = ""
    @State private var odometer = ""
    @State private var fuelType = "Petrol"

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var savedVehicle: Vehicle?

    @State private var showValidation = false
    @State private var validationMessage = ""

    @State private var showSuccess = false
    @State private var isSaving = false
    @State private var isLoadingPhoto = false

    // MARK: - Options

    private let years = Array(
        1980...(Calendar.current.component(.year, from: Date()) + 1)
    ).reversed()

    private let fuelTypes = [
        "Petrol",
        "Diesel",
        "Electric",
        "Hybrid",
        "CNG"
    ]

    // MARK: - Body

    var body: some View {

        ZStack {

            backgroundBubbles()
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {

                VStack(alignment: .leading, spacing: 22) {

                    headerSection

                    titleSection

                    vehicleTypeSection

                    // MARK: Brand

                    inputField(
                        "Brand",
                        placeholder: "e.g. Royal Enfield, Honda, BMW",
                        text: $brand,
                        capitalization: .words
                    )

                    // MARK: Model

                    inputField(
                        "Model",
                        placeholder: "e.g. Classic 350, City, Activa",
                        text: $model,
                        capitalization: .words
                    )

                    // MARK: Year

                    yearSection

                    // MARK: Registration Number

                    inputField(
                        "Registration Number",
                        placeholder: "e.g. GJ 01 AB 1234",
                        text: $registrationNumber,
                        capitalization: .characters
                    )

                    // MARK: Odometer

                    inputField(
                        "Current Odometer (km)",
                        placeholder: "e.g. 12500",
                        text: $odometer,
                        capitalization: .never,
                        keyboard: .numberPad
                    )

                    // MARK: Fuel Type

                    fuelTypeSection

                    // MARK: Vehicle Photo

                    photoSection

                    // MARK: Validation Message

                    if showValidation {

                        HStack(alignment: .top, spacing: 8) {

                            Image(
                                systemName: "exclamationmark.circle.fill"
                            )

                            Text(validationMessage)
                        }
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                        .padding()
                        .background(Color.red.opacity(0.08))
                        .clipShape(
                            RoundedRectangle(cornerRadius: 14)
                        )
                    }
                }
                .padding()
            }
            .scrollDismissesKeyboard(.interactively)
        }

        // MARK: - Fixed Bottom Button

        .safeAreaInset(edge: .bottom, spacing: 0) {

            if !isInputFocused {

                submitButton
                    .padding(.horizontal)
                    .padding(.vertical, 12)
                    .background(.ultraThinMaterial)
            }
        }

        // MARK: - Navigation

        .toolbar(.visible, for: .navigationBar)
        .navigationBarBackButtonHidden(false)
        .navigationBarTitleDisplayMode(.inline)

        .toolbar {

            ToolbarItemGroup(placement: .keyboard) {

                Spacer()

                Button("Done") {

                    isInputFocused = false
                }
                .fontWeight(.semibold)
            }
        }

        // MARK: - Success Confirmation

        .alert(
            "Vehicle Added",
            isPresented: $showSuccess
        ) {

            Button("Go to Garage") {

                if let onComplete {

                    onComplete()

                } else {

                    dismiss()
                }
            }

        } message: {

            Text(
                "\(savedVehicle?.displayName ?? "Your vehicle") has been added to your garage."
            )
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {

        HStack {

            Image(systemName: vehicleType.iconName)
                .font(.title2)
                .foregroundStyle(.blue)
                .frame(width: 48, height: 48)
                .background(.ultraThinMaterial)
                .clipShape(Circle())

            Spacer()

            Text("Step 2 of 2")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.blue)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
        }
    }

    // MARK: - Title Section

    private var titleSection: some View {

        VStack(alignment: .leading, spacing: 6) {

            Text("Tell us about")
                .font(.largeTitle.bold())

            Text("your \(vehicleType.rawValue.lowercased())")
                .font(.largeTitle.bold())
                .foregroundStyle(.blue)

            Text("Enter the details you want to track in AutoPilot.")
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Vehicle Type Section

    private var vehicleTypeSection: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("Vehicle Type")
                .font(.headline)

            HStack {

                Image(systemName: vehicleType.iconName)
                    .foregroundStyle(.blue)

                Text(vehicleType.rawValue)

                Spacer()

                Text("Selected in Step 1")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(
                RoundedRectangle(cornerRadius: 18)
            )
        }
    }

    // MARK: - Year Section

    private var yearSection: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("Year")
                .font(.headline)

            Picker(
                "Year",
                selection: $year
            ) {

                ForEach(years, id: \.self) { year in

                    Text(String(year))
                        .tag(year)
                }
            }
            .pickerStyle(.menu)
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(
                RoundedRectangle(cornerRadius: 18)
            )
        }
    }

    // MARK: - Fuel Type Section

    private var fuelTypeSection: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("Fuel Type")
                .font(.headline)

            Picker(
                "Fuel Type",
                selection: $fuelType
            ) {

                ForEach(fuelTypes, id: \.self) { fuel in

                    Text(fuel)
                        .tag(fuel)
                }
            }
            .pickerStyle(.menu)
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(
                RoundedRectangle(cornerRadius: 18)
            )
        }
    }

    // MARK: - Photo Section

    private var photoSection: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("Vehicle Photo (Optional)")
                .font(.headline)

            PhotosPicker(
                selection: $selectedPhoto,
                matching: .images
            ) {

                HStack(spacing: 12) {

                    // Loading Indicator

                    if isLoadingPhoto {

                        ProgressView()
                            .frame(width: 72, height: 58)

                    } else if let photoData,
                              let uiImage = UIImage(data: photoData) {

                        // Selected Image

                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 72, height: 58)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 12)
                            )

                    } else {

                        // Default Image

                        Image(systemName: "camera.fill")
                            .font(.title2)
                            .foregroundStyle(.blue)
                            .frame(width: 72, height: 58)
                            .background(Color.blue.opacity(0.1))
                            .clipShape(
                                RoundedRectangle(cornerRadius: 12)
                            )
                    }

                    VStack(alignment: .leading, spacing: 4) {

                        Text(
                            isLoadingPhoto
                            ? "Loading photo..."
                            : photoData == nil
                            ? "Choose a vehicle photo"
                            : "Photo selected"
                        )
                        .font(.subheadline.weight(.semibold))

                        Text("Optional — you can skip this")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .foregroundStyle(.secondary)
                }
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(
                    RoundedRectangle(cornerRadius: 18)
                )
            }
            .disabled(isLoadingPhoto || isSaving)

            // MARK: Load Selected Photo

            .onChange(of: selectedPhoto) { _, item in

                guard let item else {
                    return
                }

                isLoadingPhoto = true

                Task {

                    defer {
                        isLoadingPhoto = false
                    }

                    do {

                        guard let data = try await item.loadTransferable(
                            type: Data.self
                        ),
                              let image = UIImage(data: data),
                              let compressedData = compressImage(image)
                        else {

                            showError(
                                "Unable to load this photo. Please choose another image."
                            )

                            return
                        }

                        photoData = compressedData

                        showValidation = false

                    } catch {

                        showError(
                            "Unable to load the selected photo."
                        )
                    }
                }
            }

            // MARK: Remove Photo

            if photoData != nil {

                Button(role: .destructive) {

                    selectedPhoto = nil
                    photoData = nil

                } label: {

                    Label(
                        "Remove Photo",
                        systemImage: "trash"
                    )
                    .font(.caption)
                }
                .disabled(isLoadingPhoto || isSaving)
            }
        }
    }

    // MARK: - Submit Button

    private var submitButton: some View {

        Button {

            saveVehicle()

        } label: {

            HStack {

                if isSaving {

                    ProgressView()
                        .tint(.white)

                    Text("Adding Vehicle...")
                        .fontWeight(.bold)

                } else {

                    Text("Add Vehicle")
                        .fontWeight(.bold)
                }

                Spacer()

                Image(systemName: "arrow.right")
                    .frame(width: 34, height: 34)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Circle())
            }
            .foregroundStyle(.white)
            .padding()
            .background(
                LinearGradient(
                    colors: [.blue, .cyan],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 20)
            )
            .opacity(
                isSaving || isLoadingPhoto ? 0.6 : 1
            )
        }
        .disabled(isSaving || isLoadingPhoto)
    }

    // MARK: - Reusable Input Field

    private func inputField(
        _ title: String,
        placeholder: String,
        text: Binding<String>,
        capitalization: TextInputAutocapitalization,
        keyboard: UIKeyboardType = .default
    ) -> some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(title)
                .font(.headline)

            TextField(
                placeholder,
                text: text
            )
            .textInputAutocapitalization(capitalization)
            .keyboardType(keyboard)
            .focused($isInputFocused)
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(
                RoundedRectangle(cornerRadius: 18)
            )
        }
    }

    // MARK: - Save Vehicle

    private func saveVehicle() {

        guard !isSaving,
              !isLoadingPhoto
        else {
            return
        }

        isInputFocused = false
        showValidation = false

        let cleanBrand = brand.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let cleanModel = model.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let cleanRegistration = registrationNumber
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )
            .uppercased()

        let cleanOdometer = odometer.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        // MARK: Validate Brand and Model

        guard !cleanBrand.isEmpty,
              !cleanModel.isEmpty
        else {

            showError(
                "Please enter both the brand and model."
            )

            return
        }

        // MARK: Validate Odometer

        if !cleanOdometer.isEmpty {

            guard let value = Int(cleanOdometer),
                  value >= 0
            else {

                showError(
                    "Please enter a valid odometer reading."
                )

                return
            }
        }

        // MARK: Validate Authentication

        guard store.currentUserID != nil else {

            showError(
                "Please sign in before adding a vehicle."
            )

            return
        }

        // MARK: Validate Photo Size

        if let photoData,
           photoData.count > 700_000 {

            showError(
                "The selected photo is too large. Please choose another photo."
            )

            return
        }

        isSaving = true

        store.clearSyncError()

        // MARK: Create Vehicle

        let vehicle = Vehicle(
            name: cleanBrand,
            model: cleanModel,
            registration: cleanRegistration.isEmpty
                ? "Not provided"
                : cleanRegistration,
            healthScore: 100,
            imageName: vehicleType.iconName,
            type: vehicleType,
            year: year,
            odometerKM: Int(cleanOdometer) ?? 0,
            fuelType: fuelType,
            photoData: photoData
        )

        // MARK: Save to Vehicle Store

        store.addVehicle(vehicle)

        // Check whether VehicleStore accepted the vehicle

        guard store.vehicles.contains(
            where: {
                $0.id == vehicle.id
            }
        ) else {

            isSaving = false

            showError(
                store.syncError
                ?? "Unable to add the vehicle. Please try again."
            )

            return
        }

        savedVehicle = vehicle

        showSuccess = true
    }

    // MARK: - Validation Error

    private func showError(_ message: String) {

        validationMessage = message

        withAnimation(.easeInOut) {

            showValidation = true
        }
    }

    // MARK: - Image Compression

    private func compressImage(
        _ image: UIImage
    ) -> Data? {

        let maxDimension: CGFloat = 1200

        let longestSide = max(
            image.size.width,
            image.size.height
        )

        guard longestSide > 0 else {
            return nil
        }

        let scale = min(
            1,
            maxDimension / longestSide
        )

        let newSize = CGSize(
            width: image.size.width * scale,
            height: image.size.height * scale
        )

        let format = UIGraphicsImageRendererFormat()

        format.scale = 1

        let renderer = UIGraphicsImageRenderer(
            size: newSize,
            format: format
        )

        let resizedImage = renderer.image { _ in

            image.draw(
                in: CGRect(
                    origin: .zero,
                    size: newSize
                )
            )
        }

        var quality: CGFloat = 0.8

        while quality >= 0.1 {

            if let data = resizedImage.jpegData(
                compressionQuality: quality
            ),
               data.count <= 700_000 {

                return data
            }

            quality -= 0.1
        }

        return nil
    }
}

// MARK: - Preview

#Preview {

    NavigationStack {

        VehicleDetails(vehicleType: .motorcycle)
            .environmentObject(VehicleStore())
    }
}
