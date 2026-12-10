//
//  LocationManager.swift
//  daybook.
//
//  Created by Advita Rao on 12/7/26.
//


import Foundation
import CoreLocation
import Combine

@MainActor
final class LocationManager: NSObject, ObservableObject {

    // MARK: - Published State

    @Published private(set) var location: CLLocation?
    @Published private(set) var authorizationStatus: CLAuthorizationStatus
    @Published private(set) var errorMessage: String?

    // MARK: - Core Location

    private let manager = CLLocationManager()

    override init() {
        authorizationStatus = manager.authorizationStatus
        super.init()

        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    // MARK: - Request Location

    func requestLocation() {
        errorMessage = nil

        switch manager.authorizationStatus {

        case .notDetermined:
            manager.requestWhenInUseAuthorization()

        case .authorizedAlways:
            manager.requestLocation()

        #if os(iOS)
        case .authorizedWhenInUse:
            manager.requestLocation()
        #endif

        case .denied, .restricted:
            errorMessage = "location access is unavailable. enable it in system settings."

        @unknown default:
            errorMessage = "unknown location permission status."
        }
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationManager: CLLocationManagerDelegate {

    nonisolated func locationManagerDidChangeAuthorization(
        _ manager: CLLocationManager
    ) {
        let status = manager.authorizationStatus

        Task { @MainActor in
            authorizationStatus = status

            if status == .authorizedAlways {
                self.manager.requestLocation()
            }

            #if os(iOS)
            else if status == .authorizedWhenInUse {
                self.manager.requestLocation()
            }
            #endif
        }
    }

    nonisolated func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        guard let latest = locations.last else { return }

        Task { @MainActor in
            location = latest
            errorMessage = nil
        }
    }

    nonisolated func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        Task { @MainActor in
            errorMessage = "couldn't determine your location."
            print("Location error: \(error)")
        }
    }
}

