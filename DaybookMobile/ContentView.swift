//
//  ContentView.swift
//  DaybookMobile
//
//  Created by Advita Rao on 12/19/26.
//
import SwiftUI

struct ContentView: View {

    @State private var selectedTab = 0
    @StateObject private var taskStore = TaskStore()

    var body: some View {
        TabView(selection: $selectedTab) {

            placeholderScreen(
                title: "Today",
                subtitle: "Your day at a glance."
            )
            .tabItem {
                Label("Today", systemImage: "sun.max")
            }
            .tag(0)

            MobileCalendarView()
                .toolbarBackground(MobileColors.surface, for: .tabBar)
                .toolbarBackground(.visible, for: .tabBar)            .tabItem {
                Label("Calendar", systemImage: "calendar")
            }
            .tag(1)

            placeholderScreen(
                title: "Tags",
                subtitle: "Everything in its place."
            )
            .tabItem {
                Label("Tags", systemImage: "tag")
            }
            .tag(2)

            placeholderScreen(
                title: "Insights",
                subtitle: "Understand where your time goes."
            )
            .tabItem {
                Label("Insights", systemImage: "chart.bar.xaxis")
            }
            .tag(3)

            placeholderScreen(
                title: "Settings",
                subtitle: "Make Daybook yours."
            )
            .tabItem {
                Label("Settings", systemImage: "gearshape")
            }
            .tag(4)
        }
        .tint(MobileColors.accent)
        .preferredColorScheme(.dark)
        .environmentObject(taskStore)
    }

    private func placeholderScreen(
        title: String,
        subtitle: String
    ) -> some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(title)
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(MobileColors.pale)

            Text(subtitle)
                .font(.system(size: 14))
                .foregroundStyle(MobileColors.muted)

            Spacer()
        }
        .padding(24)
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: .topLeading
        )
        .background(MobileColors.background)
        .toolbarBackground(MobileColors.surface, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
    }
}

#Preview {
    ContentView()
}
