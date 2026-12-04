//
//  DiningHall.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import Foundation
import CoreLocation

struct DiningHall: Identifiable, Hashable {
    let id: String
    let name: String
    let building: String
    let latitude: Double
    let longitude: Double
    let imageName: String
    let hoursArea: String

    var coordinate: CLLocationCoordinate2D {
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var reviewKey: String {
        return "hall-\(id)"
    }

    var location: CLLocation {
        return CLLocation(latitude: latitude, longitude: longitude)
    }

    static let all: [DiningHall] = [
        DiningHall(id: "21", name: "Lower Live", building: "Corcoran Commons", latitude: 42.338047, longitude: -71.167734, imageName: "lowerlive", hoursArea: "Lower Live"),
        DiningHall(id: "121", name: "Addie's", building: "Corcoran Commons", latitude: 42.337847, longitude: -71.167734, imageName: "addies", hoursArea: "Addie's"),
        DiningHall(id: "23", name: "Carney's", building: "McElroy Commons", latitude: 42.33319, longitude: -71.17245, imageName: "carneyhall", hoursArea: "Carney's Dining Room"),
        DiningHall(id: "123", name: "Eagle's Nest", building: "McElroy Commons", latitude: 42.33349, longitude: -71.17265, imageName: "eaglesnest", hoursArea: "Eagles' Nest"),
        DiningHall(id: "28", name: "Stuart Hall", building: "Newton Campus", latitude: 42.34175, longitude: -71.19398, imageName: "stuarthall", hoursArea: "Stuart Hall Dining Room"),
        DiningHall(id: "02", name: "Hillside Cafe", building: "Maloney Hall", latitude: 42.33632, longitude: -71.16827, imageName: "hillsidecafe", hoursArea: "Hillside Cafe"),
        DiningHall(id: "25", name: "Lyons Hall", building: "Lyons Hall", latitude: 42.33497, longitude: -71.17090, imageName: "lyonshall", hoursArea: "Lyons Dining Area"),
        DiningHall(id: "40", name: "Brookline Dining", building: "Brookline Campus", latitude: 42.32083, longitude: -71.15642, imageName: "brookline", hoursArea: "Brookline Dining")
    ]
}
