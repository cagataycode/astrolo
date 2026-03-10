//
//  CachedTransit.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import Foundation
import SwiftData

@Model
final class CachedTransit {
    var id: UUID
    var date: Date
    var planet: String
    var aspect: String
    var house: Int
    var interpretation: String
    var ekol: String // "Batı", "Evrim", etc.
    var expiresAt: Date

    init(
        id: UUID = UUID(),
        date: Date,
        planet: String,
        aspect: String,
        house: Int,
        interpretation: String,
        ekol: String,
        expiresAt: Date
    ) {
        self.id = id
        self.date = date
        self.planet = planet
        self.aspect = aspect
        self.house = house
        self.interpretation = interpretation
        self.ekol = ekol
        self.expiresAt = expiresAt
    }

    var isExpired: Bool {
        Date() > expiresAt
    }
}
