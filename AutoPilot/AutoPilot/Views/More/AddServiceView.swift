//
//  AddServiceView.swift
//  AutoPilot
//
//  Created by Nitin on 09/09/26.
//

import SwiftUI

struct AddServiceView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var serviceType = ""
    @State private var workshop = ""
    @State private var cost = ""
    @State private var mileage = ""
    @State private var notes = ""
    @State private var serviceDate = Date()

    var body: some View {

        ZStack {

            backgroundBubbles()

            ScrollView {

                VStack(spacing: 20) {

                    HStack {

                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .frame(width: 42, height: 42)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                        }

                        Spacer()

                        Text("Add Service")
                            .font(.title2.bold())

                        Spacer()

                        Color.clear
                            .frame(width: 42)
                    }

                  

                        VStack(spacing: 18) {

                            InputField(
                                title: "Service Type",
                                icon: "wrench.and.screwdriver.fill",
                                text: $serviceType
                            )

                            InputField(
                                title: "Workshop",
                                icon: "building.2.fill",
                                text: $workshop
                            )

                            InputField(
                                title: "Cost",
                                icon: "indianrupeesign",
                                text: $cost
                            )
                            .keyboardType(.decimalPad)

                            InputField(
                                title: "Odometer",
                                icon: "speedometer",
                                text: $mileage
                            )
                            .keyboardType(.numberPad)

                            DatePicker(
                                "Service Date",
                                selection: $serviceDate,
                                displayedComponents: .date
                            )
                        }.glassCard()
                    

                    

                        VStack(alignment: .leading, spacing: 10) {

                            Text("Notes")
                                .font(.headline)

                            TextEditor(text: $notes)
                                .frame(height: 120)
                                .scrollContentBackground(.hidden)
                                .padding(8)
                                .background(.white.opacity(0.25))
                                .clipShape(RoundedRectangle(cornerRadius: 15))
                        }.glassCard()
                    
                    

                    Button {

                        dismiss()

                    } label: {

                        Text("Save Service")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [.blue, .indigo],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                }
                .padding()
            }
        }
        .navigationBarHidden(true)
    }
}
