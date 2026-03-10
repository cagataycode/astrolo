//
//  User.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import Foundation
import SwiftData

@Model
final class User {
    var id: UUID
    var name: String
    var createdAt: Date
    var settings: UserSettings?
    @Relationship(deleteRule: .cascade, inverse: \BirthData.user) 
    var birthData: BirthData?
    @Relationship(deleteRule: .cascade) 
    var cachedTransits: [CachedTransit]

    init(id: UUID = UUID(), name: String = "", createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
        self.cachedTransits = []
    }
}
