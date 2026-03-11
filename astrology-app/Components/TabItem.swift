//
//  TabItem.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import SwiftUI

enum TabItem: String, CaseIterable {
    case home = "Home"
    case chart = "Chart"
    case profile = "Profile"
    
    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .chart: return "sparkles"
        case .profile: return "person.fill"
        }
    }
}
