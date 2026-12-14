# AutoPilot — submission repair pass

This is a repaired version of the uploaded SwiftUI project. Existing Liquid Glass styling and the current screen structure have been preserved where possible.

## Main changes

- Added a shared `VehicleStore` and a complete Codable `Vehicle` model in `AutoPilot/AutoPilot/Models.swift`.
- Vehicle, expense, service, reminder and document metadata are saved locally using `UserDefaults`/JSON. This is local persistence, not cloud sync.
- Fixed the Add Vehicle flow so Step 1's selected type is passed to Step 2, the user-entered brand/model/year/registration/odometer/fuel type/photo are used to create a real vehicle, and the success screen displays that vehicle.
- The Garage now displays the user's saved vehicles rather than the BMW/Porsche/Royal Enfield sample array.
- Home, Vehicle Details, Expenses, Service History, Reminders, Documents and Profile now read from the shared store rather than presenting the previous fixed sample values.
- Add Expense and Add Service now validate and save records. Totals and recent activity are calculated from saved records.
- Added reminder creation/deletion and local notification scheduling (requires notification permission).
- Added document importing for PDF/images, a 10 MB file limit, local file storage, and a share/export action.
- Made the five-item bottom navigation switch between Home, Garage, Expenses and Documents, with More opening a sheet.
- Added basic form validation to login/sign-up demo flows, changed launch to show Login first, persisted profile fields, and applied Dark Mode globally.
- Connected the settings rows to explanatory screens rather than leaving them inert.

## Important limitations

- **Real authentication is not implemented.** Login/sign-up validation is demo-only; Apple/Google sign-in and password reset require an authentication provider.
- **Firebase/cloud sync is not configured.** The current data store is local to the device. Do not present cloud backup or multi-device sync as working.
- Data is stored in local app preferences and the app's Documents directory. This is appropriate for a demo-sized semester project, not a production database architecture.
- Some secondary support/help content remains informational. The service invoice attachment field and full edit/delete workflows for vehicles/expenses are not implemented in this pass.
- I could run Swift syntax parsing on the source files, but this environment does not have Xcode or an iOS Simulator. Open the project in Xcode and run a full build before submission.

## How to test in Xcode

1. Open `AutoPilot/AutoPilot.xcodeproj`.
2. Select the `AutoPilot` scheme and an iPhone simulator.
3. Build and run.
4. Create a vehicle of each type and verify the success screen and Garage show the exact entered brand, model, year and registration.
5. Add two vehicles, switch between them, and confirm each screen follows the selected vehicle.
6. Add an expense, a service, a reminder, and a document. Navigate away and return; verify each record remains.
7. Test notification permission and a future reminder date.
8. Toggle Dark Mode and confirm it applies throughout the app.
