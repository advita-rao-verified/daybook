//
//  WeatherService.swift
//  daybook.
//
//  Created by Advita Rao on 12/7/26.
//


import Foundation

// MARK: - Weather Data

struct CurrentWeather: Decodable {
    let temperature: Double
    let apparentTemperature: Double
    let humidity: Int
    let windSpeed: Double
    let weatherCode: Int

    enum CodingKeys: String, CodingKey {
        case temperature = "temperature_2m"
        case apparentTemperature = "apparent_temperature"
        case humidity = "relative_humidity_2m"
        case windSpeed = "wind_speed_10m"
        case weatherCode = "weather_code"
    }
}

private struct WeatherResponse: Decodable {
    let current: CurrentWeather
}

// MARK: - Weather Service

enum WeatherService {

    static func fetchWeather(
        latitude: Double,
        longitude: Double
    ) async throws -> CurrentWeather {

        var components = URLComponents(
            string: "https://api.open-meteo.com/v1/forecast"
        )!

        components.queryItems = [
            URLQueryItem(
                name: "latitude",
                value: String(latitude)
            ),
            URLQueryItem(
                name: "longitude",
                value: String(longitude)
            ),
            URLQueryItem(
                name: "current",
                value: [
                    "temperature_2m",
                    "apparent_temperature",
                    "relative_humidity_2m",
                    "wind_speed_10m",
                    "weather_code"
                ].joined(separator: ",")
            ),
            URLQueryItem(
                name: "temperature_unit",
                value: "fahrenheit"
            ),
            URLQueryItem(
                name: "wind_speed_unit",
                value: "mph"
            )
        ]

        guard let url = components.url else {
            throw URLError(.badURL)
        }

        let (data, response) = try await URLSession.shared.data(
            from: url
        )

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode)
        else {
            throw URLError(.badServerResponse)
        }

        let decoder = JSONDecoder()
        return try decoder.decode(
            WeatherResponse.self,
            from: data
        ).current
    }
}
