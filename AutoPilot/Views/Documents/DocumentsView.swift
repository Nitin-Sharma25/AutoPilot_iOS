import SwiftUI
import UniformTypeIdentifiers

struct DocumentsView: View {
    @EnvironmentObject private var store: VehicleStore
    @State private var showImporter = false
    @State private var importError: String?
    var body: some View {
        ZStack {
            backgroundBubbles()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    DocumentsHeaderView()
                    if let vehicle = store.selectedVehicle {
                        HStack(spacing: 14) {
                            Image(systemName: vehicle.type.iconName).resizable().scaledToFit().foregroundStyle(.blue.gradient).frame(width: 76, height: 68)
                            VStack(alignment: .leading, spacing: 5) { Text(vehicle.model).font(.title3.bold()); Text(vehicle.name).foregroundStyle(.secondary); Text(vehicle.registration).font(.caption).foregroundStyle(.secondary) }
                            Spacer()
                        }.glassCard()
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Your Documents").font(.headline)
                            let docs = store.documents(for: vehicle)
                            if docs.isEmpty {
                                VStack(spacing: 10) { Image(systemName: "doc.text").font(.largeTitle).foregroundStyle(.secondary); Text("No documents yet").font(.headline); Text("Upload your RC, insurance, PUC certificate or service invoices.").font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center) }.frame(maxWidth: .infinity).padding(20)
                            } else {
                                ForEach(docs) { document in
                                    HStack(spacing: 12) {
                                        Image(systemName: "doc.text.fill").foregroundStyle(.blue).font(.title2)
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(document.title).font(.subheadline.weight(.semibold))
                                            Text(document.fileName).font(.caption).foregroundStyle(.secondary)
                                            Text("Added \(document.addedDate.formatted(date: .abbreviated, time: .omitted))").font(.caption2).foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        ShareLink(item: URL(fileURLWithPath: document.filePath)) { Image(systemName: "square.and.arrow.up").foregroundStyle(.blue) }
                                    }.padding(.vertical, 6)
                                }
                            }
                        }.glassCard()
                        Button { showImporter = true } label: { Label("Upload Document", systemImage: "icloud.and.arrow.up").fontWeight(.semibold).foregroundStyle(.white).frame(maxWidth: .infinity).padding().background(LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing)).clipShape(RoundedRectangle(cornerRadius: 20)) }
                    } else {
                        Text("Add a vehicle in Garage before attaching documents.").foregroundStyle(.secondary).glassCard()
                    }
                    if let importError { Text(importError).font(.footnote).foregroundStyle(.red) }
                }.padding().padding(.bottom, 30)
            }
        }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.pdf, .image], allowsMultipleSelection: false) { result in
            guard let vehicle = store.selectedVehicle else { return }
            switch result {
            case .success(let urls):
                guard let url = urls.first else { return }
                let access = url.startAccessingSecurityScopedResource()
                defer { if access { url.stopAccessingSecurityScopedResource() } }
                do {
                    let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
                    let size = (attributes[.size] as? NSNumber)?.intValue ?? 0
                    guard size <= 10 * 1024 * 1024 else { importError = "Please choose a file smaller than 10 MB."; return }
                    let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("VehicleDocuments", isDirectory: true)
                    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
                    let destination = folder.appendingPathComponent(UUID().uuidString + "-" + url.lastPathComponent)
                    try FileManager.default.copyItem(at: url, to: destination)
                    let name = url.deletingPathExtension().lastPathComponent
                    store.addDocument(VehicleDocument(vehicleID: vehicle.id, title: name, fileName: url.lastPathComponent, addedDate: Date(), filePath: destination.path))
                    importError = nil
                } catch { importError = "Could not read that file. Please try another one." }
            case .failure:
                importError = "Document selection was cancelled or failed."
            }
        }
    }
}

struct DocumentsHeaderView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack { Spacer(); Image(systemName: "doc.text.fill").font(.title3).foregroundStyle(.blue).frame(width: 48, height: 48).background(.ultraThinMaterial).clipShape(Circle()) }
            Text("Documents").font(.system(size: 38, weight: .bold))
            Text("Your vehicle documents in one place").foregroundStyle(.secondary)
        }
    }
}

#Preview { DocumentsView().environmentObject(VehicleStore()) }
