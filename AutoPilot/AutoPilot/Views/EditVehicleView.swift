import SwiftUI
import PhotosUI
import UIKit

struct EditVehicleView: View {

    let vehicle: Vehicle

    @EnvironmentObject private var store: VehicleStore

    @Environment(\.dismiss) private var dismiss

    // MARK: - Vehicle States

    @State private var brand: String
    @State private var model: String
    @State private var registration: String
    @State private var type: VehicleType
    @State private var year: Int
    @State private var odometer: String
    @State private var fuelType: String
    @State private var purchaseDate: Date

    // MARK: - Photo States

    @State private var photoData: Data?
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var isLoadingPhoto = false

    // MARK: - UI States

    @State private var isSaving = false
    @State private var showError = false
    @State private var errorMessage = ""

    // MARK: - Initialization

    init(vehicle: Vehicle) {

        self.vehicle = vehicle

        _brand = State(
            initialValue: vehicle.name
        )

        _model = State(
            initialValue: vehicle.model
        )

        _registration = State(
            initialValue: vehicle.registration
        )

        _type = State(
            initialValue: vehicle.type
        )

        _year = State(
            initialValue: vehicle.year
        )

        _odometer = State(
            initialValue: String(vehicle.odometerKM)
        )

        _fuelType = State(
            initialValue: vehicle.fuelType
        )

        _purchaseDate = State(
            initialValue: vehicle.purchaseDate
        )

        _photoData = State(
            initialValue: vehicle.photoData
        )
    }

    // MARK: - Year Options

    private var years: [Int] {

        let currentYear = Calendar.current.component(
            .year,
            from: Date()
        )

        return Array(
            Set(
                Array(1980...(currentYear + 1)) +
                [vehicle.year]
            )
        )
        .sorted(by: >)
    }

    // MARK: - Fuel Options

    private var fuelTypes: [String] {

        let standard = [
            "Petrol",
            "Diesel",
            "Electric",
            "Hybrid",
            "CNG"
        ]

        return standard.contains(vehicle.fuelType)
            ? standard
            : standard + [vehicle.fuelType]
    }

    // MARK: - Body

    var body: some View {

        ZStack {

            // MARK: Background

            backgroundBubbles()

            ScrollView(showsIndicators: false) {

                VStack(alignment: .leading, spacing: 20) {

                    // MARK: Header

                    header

                    // MARK: Vehicle Photo

                    photoSection

                    // MARK: Vehicle Information

                    VStack(alignment: .leading, spacing: 16) {

                        Text("Vehicle Information")
                            .font(.headline)

                        // Brand

                        inputField(
                            "Brand",
                            placeholder: "Vehicle brand",
                            text: $brand
                        )

                        // Model

                        inputField(
                            "Model",
                            placeholder: "Vehicle model",
                            text: $model
                        )

                        // Vehicle Type

                        pickerField("Vehicle Type") {

                            Picker(
                                "Vehicle Type",
                                selection: $type
                            ) {

                                ForEach(
                                    VehicleType.allCases
                                ) { item in

                                    Label(
                                        item.rawValue,
                                        systemImage: item.iconName
                                    )
                                    .tag(item)
                                }
                            }
                            .pickerStyle(.menu)
                        }

                        // Registration Number

                        inputField(
                            "Registration Number",
                            placeholder: "GJ 01 AB 1234",
                            text: $registration,
                            capitalization: .characters
                        )

                        // Model Year

                        pickerField("Model Year") {

                            Picker(
                                "Model Year",
                                selection: $year
                            ) {

                                ForEach(
                                    years,
                                    id: \.self
                                ) {

                                    Text(String($0))
                                        .tag($0)
                                }
                            }
                            .pickerStyle(.menu)
                        }

                        // Odometer

                        inputField(
                            "Odometer (km)",
                            placeholder: "Current distance",
                            text: $odometer,
                            capitalization: .never,
                            keyboard: .numberPad
                        )

                        // Fuel Type

                        pickerField("Fuel Type") {

                            Picker(
                                "Fuel Type",
                                selection: $fuelType
                            ) {

                                ForEach(
                                    fuelTypes,
                                    id: \.self
                                ) {

                                    Text($0)
                                        .tag($0)
                                }
                            }
                            .pickerStyle(.menu)
                        }

                        // Purchase Date

                        DatePicker(
                            "Purchase Date",
                            selection: $purchaseDate,
                            displayedComponents: .date
                        )
                    }
                    .glassCard()
                    .disabled(isSaving)

                    // MARK: Save Changes

                    saveButton
                }
                .padding()
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .toolbar(.hidden, for: .navigationBar)
        .interactiveDismissDisabled(isSaving)

        // MARK: Load Selected Photo

        .task(id: selectedPhoto) {

            guard let item = selectedPhoto else {

                isLoadingPhoto = false
                return
            }

            isLoadingPhoto = true

            defer {

                if selectedPhoto == item {
                    isLoadingPhoto = false
                }
            }

            do {

                guard let data = try await item.loadTransferable(
                    type: Data.self
                ),
                      let image = UIImage(data: data),
                      let compressed = compressedPhoto(image)
                else {

                    throw NSError(
                        domain: "AutoPilot",
                        code: 1,
                        userInfo: [
                            NSLocalizedDescriptionKey:
                                "Unable to load the selected photo."
                        ]
                    )
                }

                guard !Task.isCancelled,
                      selectedPhoto == item
                else {
                    return
                }

                photoData = compressed

            } catch {

                guard !Task.isCancelled,
                      selectedPhoto == item
                else {
                    return
                }

                showValidation(
                    error.localizedDescription
                )
            }
        }

        // MARK: Validation Alert

        .alert(
            "Edit Vehicle",
            isPresented: $showError
        ) {

            Button("OK", role: .cancel) {}

        } message: {

            Text(errorMessage)
        }
    }

    // MARK: - Header

    private var header: some View {

        HStack {

            Button {

                dismiss()

            } label: {

                Image(systemName: "xmark")
                    .font(.headline)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Cancel editing")

            Spacer()

            Text("Edit Vehicle")
                .font(.title2.bold())

            Spacer()

            Color.clear
                .frame(width: 44, height: 44)
        }
        .disabled(isSaving)
    }

    // MARK: - Photo Section

    private var photoSection: some View {

        VStack(spacing: 12) {

            Group {

                if let photoData,
                   let image = UIImage(data: photoData) {

                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 180)
                        .frame(maxWidth: .infinity)
                        .clipped()

                } else {

                    Image(systemName: type.iconName)
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(.blue.gradient)
                        .frame(height: 90)
                        .frame(maxWidth: .infinity)
                        .frame(height: 180)
                }
            }
            .clipShape(
                RoundedRectangle(cornerRadius: 18)
            )

            // MARK: Change Photo

            PhotosPicker(
                selection: $selectedPhoto,
                matching: .images
            ) {

                HStack {

                    if isLoadingPhoto {

                        ProgressView()
                    }

                    Label(
                        "Change Photo",
                        systemImage: "photo"
                    )
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.blue)
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
            }

            // MARK: Remove Photo

            if photoData != nil {

                Button(
                    "Remove Photo",
                    role: .destructive
                ) {

                    selectedPhoto = nil
                    photoData = nil
                }
                .font(.footnote)
                .disabled(isLoadingPhoto)
            }
        }
        .glassCard()
        .disabled(isSaving)
    }

    // MARK: - Save Button

    private var saveButton: some View {

        Button {

            saveChanges()

        } label: {

            HStack(spacing: 10) {

                if isSaving {

                    ProgressView()
                        .tint(.white)

                } else {

                    Image(systemName: "checkmark")
                }

                Text(
                    isSaving
                    ? "Saving Changes..."
                    : "Save Changes"
                )
                .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .foregroundStyle(.white)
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
        }
        .disabled(isSaving || isLoadingPhoto)
        .opacity(
            isSaving || isLoadingPhoto ? 0.7 : 1
        )
    }

    // MARK: - Reusable Input Field

    private func inputField(
        _ title: String,
        placeholder: String,
        text: Binding<String>,
        capitalization: TextInputAutocapitalization = .words,
        keyboard: UIKeyboardType = .default
    ) -> some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(title)
                .font(.subheadline.weight(.semibold))

            TextField(
                placeholder,
                text: text
            )
            .textInputAutocapitalization(capitalization)
            .keyboardType(keyboard)
            .autocorrectionDisabled()
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(
                RoundedRectangle(cornerRadius: 14)
            )
        }
    }

    // MARK: - Reusable Picker

    private func pickerField<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(title)
                .font(.subheadline.weight(.semibold))

            content()
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
                .padding(8)
                .background(.ultraThinMaterial)
                .clipShape(
                    RoundedRectangle(cornerRadius: 14)
                )
        }
    }

    // MARK: - Normalize Registration Number

    private func normalizedRegistration(
        _ value: String
    ) -> String {

        value.uppercased().filter {
            $0.isLetter || $0.isNumber
        }
    }

    // MARK: - Save Changes Function

    private func saveChanges() {

        guard !isSaving,
              !isLoadingPhoto
        else {
            return
        }

        let cleanBrand = brand.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let cleanModel = model.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let cleanRegistration = registration
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )
            .uppercased()

        // Validate Brand and Model

        guard !cleanBrand.isEmpty,
              !cleanModel.isEmpty
        else {

            showValidation(
                "Please enter the vehicle brand and model."
            )

            return
        }

        // Validate Odometer

        guard let distance = Int(
            odometer.trimmingCharacters(
                in: .whitespacesAndNewlines
            )
        ),
              distance >= 0
        else {

            showValidation(
                "Please enter a valid odometer reading."
            )

            return
        }

        // Validate Duplicate Registration

        let registrationKey = normalizedRegistration(
            cleanRegistration
        )

        let isUnspecified =
            registrationKey.isEmpty ||
            registrationKey == "NOTPROVIDED"

        if !isUnspecified &&
            store.vehicles.contains(where: {

                $0.id != vehicle.id &&

                normalizedRegistration(
                    $0.registration
                ) == registrationKey

            }) {

            showValidation(
                "A vehicle with this registration number already exists."
            )

            return
        }

        // Retrieve Existing Vehicle

        guard var updatedVehicle = store.vehicles.first(
            where: {
                $0.id == vehicle.id
            }
        ) else {

            showValidation(
                "This vehicle is no longer available."
            )

            return
        }

        // MARK: Update Vehicle Details

        updatedVehicle.name = cleanBrand
        updatedVehicle.model = cleanModel

        updatedVehicle.registration = isUnspecified
            ? "Not provided"
            : cleanRegistration

        updatedVehicle.type = type
        updatedVehicle.imageName = type.iconName
        updatedVehicle.year = year
        updatedVehicle.odometerKM = distance
        updatedVehicle.fuelType = fuelType
        updatedVehicle.purchaseDate = purchaseDate
        updatedVehicle.photoData = photoData

        isSaving = true

        // MARK: Save to Firebase

        Task { @MainActor in

            defer {
                isSaving = false
            }

            do {

                try await store.saveVehicleEdits(
                    updatedVehicle
                )

                dismiss()

            } catch {

                showValidation(
                    error.localizedDescription
                )
            }
        }
    }

    // MARK: - Validation Error

    private func showValidation(_ message: String) {

        errorMessage = message

        showError = true
    }

    // MARK: - Photo Compression

    private func compressedPhoto(
        _ image: UIImage
    ) -> Data? {

        let longestSide = max(
            image.size.width,
            image.size.height
        )

        guard longestSide > 0 else {
            return nil
        }

        let scale = min(
            1,
            1200 / longestSide
        )

        let size = CGSize(
            width: max(1, image.size.width * scale),
            height: max(1, image.size.height * scale)
        )

        let format = UIGraphicsImageRendererFormat()

        format.scale = 1

        let resized = UIGraphicsImageRenderer(
            size: size,
            format: format
        )
        .image { _ in

            image.draw(
                in: CGRect(
                    origin: .zero,
                    size: size
                )
            )
        }

        let qualities: [CGFloat] = [
            0.75,
            0.6,
            0.45,
            0.3,
            0.15
        ]

        for quality in qualities {

            if let data = resized.jpegData(
                compressionQuality: quality
            ),
               data.count <= 700_000 {

                return data
            }
        }

        return nil
    }
}

// MARK: - Preview

#Preview {

    NavigationStack {

        EditVehicleView(
            vehicle: Vehicle(
                name: "Mahindra",
                model: "Thar Roxx",
                registration: "GJ27EH2920",
                type: .car
            )
        )
        .environmentObject(VehicleStore())
    }
}
