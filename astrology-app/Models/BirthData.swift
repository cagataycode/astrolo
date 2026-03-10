//
//  BirthData.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import Foundation
import SwiftData

@Model
final class BirthData {
    var id: UUID
    var date: Date
    var timeHour: Int
    var timeMinute: Int
    var latitude: Double
    var longitude: Double
    var city: String
    var timezone: String
    var user: User?

    init(
        id: UUID = UUID(),
        date: Date,
        timeHour: Int = 0,
        timeMinute: Int = 0,
        latitude: Double,
        longitude: Double,
        city: String,
        timezone: String
    ) {
        self.id = id
        self.date = date
        self.timeHour = timeHour
        self.timeMinute = timeMinute
        self.latitude = latitude
        self.longitude = longitude
        self.city = city
        self.timezone = timezone
    }

    var timeAsDateComponents: DateComponents {
        DateComponents(hour: timeHour, minute: timeMinute)
    }
}
