//
//  DocumentsView.swift
//  AutoPilot
//
//  Created by Nitin on 28/07/26.
//

import SwiftUI

import SwiftUI

struct DocumentsView: View {

    var body: some View {

        ZStack {

            backgroundBubbles()

            ScrollView(showsIndicators: false) {

                VStack(spacing: 20) {

                    DocumentsHeaderView()

                    DocumentsVehicleCardView()
                    
                    DocumentsListView()

                    UploadDocumentCardView()
                }
                .padding()
            }
        }
    }
}

struct DocumentsHeaderView: View {

    var body: some View {

        VStack(alignment: .leading, spacing: 12) {

            HStack {

                Spacer()

                ZStack(alignment: .topTrailing) {

                    Button {

                    } label: {

                        Image(systemName: "bell")
                            .font(.title3)
                            .frame(width: 52, height: 52)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }

                    Circle()
                        .fill(.blue)
                        .frame(width: 10, height: 10)
                }
            }

            Text("Documents")
                .font(.system(size: 38, weight: .bold))

            Text("All your vehicle documents in one place")
                .foregroundColor(.secondary)
        }
    }
}


#Preview {
    DocumentsView()
}
