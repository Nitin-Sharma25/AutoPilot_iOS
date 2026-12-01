//
//  HomeHeader.swift
//  AutoPilot
//
//  Created by Nitin on 14/07/26.
//

import SwiftUI

// MARK: - HOME VIEW

struct HomeView: View {
    @EnvironmentObject private var store: VehicleStore
    enum Tab: Int { case home, garage, expenses, documents }
    @State private var selectedTab: Tab = .home
    @State private var showMore = false
    init(initialTab: Int = 0) { _selectedTab = State(initialValue: Tab(rawValue: initialTab) ?? .home) }

    var body: some View {
        Group {
            switch selectedTab {
            case .home: homeDashboard
            case .garage: GarageView()
            case .expenses: ExpensesView()
            case .documents: DocumentsView()
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            HStack(spacing: 0) {
                tabButton("house.fill", title: "Home", selected: selectedTab == .home) { selectedTab = .home }
                tabButton("car.fill", title: "Garage", selected: selectedTab == .garage) { selectedTab = .garage }
                tabButton("indianrupeesign.circle.fill", title: "Expenses", selected: selectedTab == .expenses) { selectedTab = .expenses }
                tabButton("folder.fill", title: "Documents", selected: selectedTab == .documents) { selectedTab = .documents }
                tabButton("ellipsis.circle.fill", title: "More", selected: false) { showMore = true }
            }
            .padding(.vertical, 10).padding(.horizontal, 5)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(0.35), lineWidth: 1))
            .shadow(color: .black.opacity(0.08), radius: 14, y: 5)
            .padding(.horizontal, 12).padding(.top, 5).padding(.bottom, 4)
            .background(.clear)
        }
        .sheet(isPresented: $showMore) {
            MoreSheetView(showMore: $showMore)
                .environmentObject(store)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .navigationBarHidden(true)
    }

    private var homeDashboard: some View {
        ZStack {
            backgroundGradient
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    HomeHeader()
                    VehicleHeroCard()
                    HStack(spacing: 16) { UpcomingServiceCard(); ExpenseSummaryCard() }
                    RecentActivityCard()
                    Spacer(minLength: 30)
                }.padding()
            }
        }
    }

    private func tabButton(_ icon: String, title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 18, weight: .semibold))
                Text(title).font(.system(size: 10, weight: selected ? .semibold : .regular))
            }
            .foregroundStyle(selected ? Color.blue : Color.secondary)
            .frame(maxWidth: .infinity).contentShape(Rectangle())
        }.buttonStyle(.plain)
    }
}

// MARK: - BACKGROUND

extension HomeView {

   var backgroundGradient: some View {
       ZStack {
           LinearGradient(
               colors: [
                   Color.white,
                   Color.blue.opacity(0.08),
                   Color.white
               ],
               startPoint: .topLeading,
               endPoint: .bottomTrailing
           )

           Circle()
               .fill(Color.blue.opacity(0.20))
               .frame(width: 240, height: 240)
               .blur(radius: 75)
               .offset(x: -140, y: -260)

           Circle()
               .fill(Color.cyan.opacity(0.18))
               .frame(width: 220, height: 220)
               .blur(radius: 75)
               .offset(x: 150, y: -30)

           Circle()
               .fill(Color.purple.opacity(0.12))
               .frame(width: 240, height: 240)
               .blur(radius: 80)
               .offset(x: 120, y: 300)
       }
       .ignoresSafeArea()
   }
}




// MARK: - STATS

struct VehicleStat: View {

    let icon: String
    let title: String
    let value: String

    var body: some View {

        VStack(spacing: 6) {

            Image(systemName: icon)
                .font(.title3)

            Text(value)
                .fontWeight(.bold)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - SERVICE CARD

struct UpcomingServiceCard: View {
    @EnvironmentObject private var store: VehicleStore
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Service History", systemImage: "wrench.and.screwdriver.fill")
            if let vehicle = store.selectedVehicle {
                Text("\(store.services(for: vehicle).count) logged").font(.title3.bold())
                Text(store.services(for: vehicle).first.map { "Last: \($0.type)" } ?? "No service recorded yet").foregroundStyle(.secondary).font(.subheadline)
            } else {
                Text("No vehicle yet").font(.title3.bold())
                Text("Add a vehicle in Garage to begin.").foregroundStyle(.secondary).font(.subheadline)
            }
            Spacer()
        }.frame(height: 145).frame(maxWidth: .infinity, alignment: .leading).glassCard()
    }
}

struct ExpenseRow: View {

    let title: String
    let amount: String

    var body: some View {

        HStack {

            Text(title)

            Spacer()

            Text(amount)
        }
    }
}

struct ActivityRow: View {

    let title: String
    let date: String

    var body: some View {

        HStack {

            Circle()
                .frame(width: 10)

            Text(title)

            Spacer()

            Text(date)
                .foregroundStyle(.secondary)
        }
    }
}

struct TabItem: View {

    let icon: String
    let title: String

    var body: some View {

        VStack(spacing: 4) {

            Image(systemName: icon)

            Text(title)
                .font(.caption2)
        }
    }
}

// MARK: - MODELS

struct QuickAction: Identifiable {

    let id = UUID()
    let title: String
    let icon: String
}

// MARK: - GLASS EFFECT

struct GlassCardModifier: ViewModifier {

    func body(content: Content) -> some View {

        content
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 28,
                    style: .continuous
                )
            )
            .overlay {
                RoundedRectangle(cornerRadius: 28)
                    .stroke(
                        Color.white.opacity(0.25),
                        lineWidth: 1
                    )
            }
    }
}

extension View {
    
    func glassCard() -> some View {
        modifier(GlassCardModifier())
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
}
