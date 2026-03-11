//
//  UserSettings.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import Foundation
import SwiftData

@Model
final class UserSettings {
    var preferredEkol: String // "Western", "Evolutionary", "Vedik"
    var notificationsEnabled: Bool
    var autoRefreshCache: Bool

    init(preferredEkol: String = "Western", notificationsEnabled: Bool = true, autoRefreshCache: Bool = true) {
        self.preferredEkol = preferredEkol
        self.notificationsEnabled = notificationsEnabled
        self.autoRefreshCache = autoRefreshCache
    }
}
