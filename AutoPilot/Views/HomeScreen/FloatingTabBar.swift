//
//  FloatingTabBar.swift
//  AutoPilot
//
//  Created by Nitin on 22/07/26.
//

import SwiftUI

struct FloatingTabBar: View {
    @Binding var showMore: Bool
    var body: some View {

        NavigationStack {
            HStack {
                NavigationLink {
                    HomeView()
                } label: {
                    TabItem(icon: "house.fill", title: "Home")
                }
                   
                Spacer()
                
                NavigationLink{
                    GarageView()
                } label: {
                    TabItem(icon: "car.fill", title: "Garage")
                }
                
                Spacer()
                
                
                NavigationLink{
                    ExpensesView()
                } label: {
                    TabItem(icon: "chart.bar.fill", title: "Expenses")
                }
                
                Spacer()
                
                NavigationLink{
                    DocumentsView()
                } label:{
                    TabItem(icon: "folder.fill", title: "Documents")
                }
                
                Spacer()
                NavigationLink{
                    MoreSheetView(showMore: $showMore)
                } label : {
                    TabItem(icon: "ellipsis.circle", title: "More")
                }
                
            }
            .padding()
            .glassCard()
            .padding()
           
        }
    }
}

#Preview {
    FloatingTabBar(showMore: .constant(false)).environmentObject(VehicleStore())
}
