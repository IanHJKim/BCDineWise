//
//  DiningHours.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import Foundation

struct HoursPage: Codable {
    var items: [HoursEntry]
}

struct HoursEntry: Codable {
    var session: String?
    var area: String?
    var days: String?
    var timeBegin: String
    var timeEnd: String
    var dateBegin: String
    var dateEnd: String

    enum CodingKeys: String, CodingKey {
        case session
        case area
        case days
        case timeBegin = "time begin"
        case timeEnd = "time end"
        case dateBegin = "date begin"
        case dateEnd = "date end"
    }
}
