//
//  DashboardView.swift
//  daybook.
//
//  Created by Advita Rao on 12/7/26.
//


import SwiftUI

struct DashboardView: View {
    var userName: String = "user"
    @State private var weather: CurrentWeather?
    @State private var weatherError: String?
    @State private var isLoadingWeather = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {

                // MARK: - Welcome

                VStack(alignment: .leading, spacing: 8) {
                    Text("DAYBOOK / DASHBOARD")
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(2.5)
                        .foregroundStyle(Color(hex: "#B98794"))

                    Text("welcome back, \(userName.lowercased()).")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundStyle(Color(hex: "#FFF0F2"))

                    Text("your day, beautifully organized.")
                        .font(.system(size: 14))
                        .foregroundStyle(Color(hex: "#BCA1AA"))
                }

                // MARK: - Weather Preview

                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("your weather", systemImage: "location")
                            .font(.system(size: 12))
                            .foregroundStyle(Color(hex: "#E5BFC7"))

                        Text(
                            weather.map {
                                "\(Int($0.temperature.rounded()))°"
                            } ?? "--°"
                        )
                            .font(.system(size: 64, weight: .light))
                            .foregroundStyle(.white)

                        Text(
                            isLoadingWeather
                                ? "loading weather..."
                                : weatherError ?? (weather == nil ? "weather unavailable" : "current conditions")
                        )
                    
                        
                            .font(.system(size: 14))
                            .foregroundStyle(Color(hex: "#F0CBD3"))
                    }

                    Spacer()

                    Image(systemName: "cloud.sun.fill")
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(
                            Color(hex: "#F3C6CE"),
                            Color(hex: "#B98794")
                        )
                        .font(.system(size: 65))
                }
                .padding(28)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background {
                    RoundedRectangle(cornerRadius: 22)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#53232F"),
                                    Color(hex: "#321821"),
                                    Color(hex: "#211219")
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(.white.opacity(0.08))
                }
            }
            .padding(32)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color(hex: "#160D11"))
        .task {
            await loadWeather()
        }
    }
    @MainActor
    private func loadWeather() async {
        isLoadingWeather = true
        weatherError = nil

        defer {
            isLoadingWeather = false
        }

        do {
            // Temporary development coordinates for San Francisco.
            // We'll replace these with the user's location next.
            weather = try await WeatherService.fetchWeather(
                latitude: 37.7749,
                longitude: -122.4194
            )
        } catch {
            weatherError = "couldn't load weather"
            print("Weather error: \(error)")
        }
    }
}

