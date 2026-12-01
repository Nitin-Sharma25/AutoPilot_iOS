import SwiftUI

struct DocumentsListView: View {
    @EnvironmentObject private var store: VehicleStore
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("All Documents").font(.title3.bold())
            if let vehicle = store.selectedVehicle {
                let documents = store.documents(for: vehicle)
                if documents.isEmpty {
                    Text("No documents uploaded yet.").font(.subheadline).foregroundStyle(.secondary)
                } else {
                    ForEach(documents) { document in
                        DocumentRowView(icon: "doc.text.fill", iconColor: .blue, title: document.title, subtitle: document.fileName, date: "Added on \(document.addedDate.formatted(date: .abbreviated, time: .omitted))", status: "Saved", statusColor: .green)
                    }
                }
            } else {
                Text("Add a vehicle first.").foregroundStyle(.secondary)
            }
        }
    }
}
#Preview { DocumentsListView().environmentObject(VehicleStore()).padding() }
