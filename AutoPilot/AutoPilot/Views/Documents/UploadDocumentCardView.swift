//
//  UploadDocumentCardView.swift
//  AutoPilot
//
//  Created by Nitin on 28/07/26.
//
import SwiftUI

struct UploadDocumentCardView: View {

    var body: some View {

        HStack {

            HStack(spacing: 16) {

                ZStack {

                    Circle()
                        .fill(.white.opacity(0.15))
                        .frame(width: 60, height: 60)

                    Image(systemName: "icloud.and.arrow.up")
                        .font(.title2)
                        .foregroundColor(.purple)
                }

                VStack(alignment: .leading, spacing: 4) {

                    Text("Upload Document")
                        .font(.headline)

                    Text("PDF, JPG, PNG (Max 10MB)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            Button {

            } label: {

                Text("Upload")
                    .fontWeight(.semibold)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 14)
                    .background(.blue)
                    .foregroundColor(.white)
                    .clipShape(Capsule())
            }
        }
        .glassCard()
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .strokeBorder(
                    style: StrokeStyle(
                        lineWidth: 1,
                        dash: [6]
                    )
                )
                .foregroundColor(.white.opacity(0.25))
        )
    }
}

#Preview {
    UploadDocumentCardView()
        .padding()
}
