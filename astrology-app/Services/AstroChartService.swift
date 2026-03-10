//
//  AstroChartService.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import Foundation
import Combine
import SwissEphemeris

@MainActor
class AstroChartService: ObservableObject {
    static let shared = AstroChartService()
    
    @Published var isCalculating = false
    
    // Aspect types used in UI
    enum AspectType: String, CaseIterable {
        case conjunction = "Conjunction" // 0°
        case sextile = "Sextile" // 60°
        case square = "Square" // 90°
        case trine = "Trine" // 120°
        case opposition = "Opposition" // 180°
        
        var symbol: String {
            switch self {
            case .conjunction: return "☌"
            case .sextile: return "⚹"
            case .square: return "□"
            case .trine: return "△"
            case .opposition: return "☍"
            }
        }
        
        var turkishName: String {
            switch self {
            case .conjunction: return "Conjunction"
            case .sextile: return "Sextile"
            case .square: return "Square"
            case .trine: return "Trine"
            case .opposition: return "Opposition"
            }
        }
    }
    
    private init() {
        // Set the ephemeris file path so Swiss Ephemeris can find its data files
        JPLFileManager.setEphemerisPath()
    }
    
    // MARK: - Natal Chart Calculation
    
    func calculateNatalChart(for birthData: BirthData) async -> [PlanetPosition] {
        isCalculating = true
        
        let birthDate = buildDate(from: birthData)
        
        var positions: [PlanetPosition] = []
        
        for planet in Planet.allCases {
            let coordinate = Coordinate(body: planet, date: birthDate)
            let zodiacCoord = coordinate.tropical
            positions.append(PlanetPosition(
                planet: planet,
                longitude: coordinate.longitude,
                sign: zodiacCoord.sign,
                degree: zodiacCoord.degree,
                minute: zodiacCoord.minute
            ))
        }
        
        isCalculating = false
        return positions
    }
    
    // MARK: - Daily Transit Calculation
    
    func calculateDailyTransits(for birthData: BirthData, date: Date) async -> [TransitInfo] {
        isCalculating = true
        
        // Calculate current (transit) planetary positions for the given date
        var transitPositions: [(planet: Planet, longitude: Double)] = []
        for planet in Planet.allCases {
            let coordinate = Coordinate(body: planet, date: date)
            transitPositions.append((planet: planet, longitude: coordinate.longitude))
        }
        
        // Calculate natal planetary positions
        let birthDate = buildDate(from: birthData)
        var natalPositions: [(planet: Planet, longitude: Double)] = []
        for planet in Planet.allCases {
            let coordinate = Coordinate(body: planet, date: birthDate)
            natalPositions.append((planet: planet, longitude: coordinate.longitude))
        }
        
        // Calculate house cusps for the birth location at the transit date
        let houses = HouseCusps(
            date: date,
            latitude: birthData.latitude,
            longitude: birthData.longitude,
            houseSystem: .placidus
        )
        let houseValues = allHouseCuspValues(houses)
        
        // Find active aspects between transit planets and natal planets
        var transits: [TransitInfo] = []
        let orb: Double = 8.0
        
        for transitPos in transitPositions {
            for natalPos in natalPositions {
                // Skip same-planet aspects for fast-moving planets (Sun-Sun, Moon-Moon)
                // but keep outer planet transits to themselves (Saturn return, etc.)
                if transitPos.planet == natalPos.planet {
                    // Only keep for slow planets (Jupiter+)
                    let slowPlanets: [Planet] = [.jupiter, .saturn, .uranus, .neptune, .pluto]
                    if !slowPlanets.contains(transitPos.planet) {
                        continue
                    }
                }
                
                if let aspect = Aspect(a: transitPos.longitude, b: natalPos.longitude, orb: orb) {
                    let aspectType = mapAspect(aspect)
                    let house = calculateHouse(longitude: transitPos.longitude, cusps: houseValues)
                    
                    let transitPlanetName = turkishPlanetName(transitPos.planet)
                    let natalPlanetName = turkishPlanetName(natalPos.planet)
                    
                    transits.append(TransitInfo(
                        planet: transitPlanetName,
                        aspect: "\(aspectType.turkishName) \(natalPlanetName)",
                        house: house,
                        date: date
                    ))
                }
            }
        }
        
        // Sort by significance: outer planet transits first, then by tightness
        let planetOrder: [Planet] = [.pluto, .neptune, .uranus, .saturn, .jupiter, .mars, .venus, .mercury, .sun, .moon]
        transits.sort { a, b in
            let indexA = planetOrder.firstIndex(where: { turkishPlanetName($0) == a.planet.components(separatedBy: " ").first ?? a.planet }) ?? 99
            let indexB = planetOrder.firstIndex(where: { turkishPlanetName($0) == b.planet.components(separatedBy: " ").first ?? b.planet }) ?? 99
            return indexA < indexB
        }
        
        // Return top 3 most significant transits
        isCalculating = false
        return Array(transits.prefix(3))
    }
    
    // MARK: - House Calculation
    
    func calculateHouseCusps(for birthData: BirthData, date: Date) -> HouseCusps {
        return HouseCusps(
            date: date,
            latitude: birthData.latitude,
            longitude: birthData.longitude,
            houseSystem: .placidus
        )
    }
    
    // MARK: - Private Helpers
    
    /// Builds a Date from BirthData, combining date + time + timezone
    private func buildDate(from birthData: BirthData) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        if let tz = TimeZone(identifier: birthData.timezone) {
            calendar.timeZone = tz
        }
        
        let dateComponents = calendar.dateComponents([.year, .month, .day], from: birthData.date)
        
        var combined = DateComponents()
        combined.year = dateComponents.year
        combined.month = dateComponents.month
        combined.day = dateComponents.day
        combined.hour = birthData.timeHour
        combined.minute = birthData.timeMinute
        combined.timeZone = calendar.timeZone
        
        return calendar.date(from: combined) ?? birthData.date
    }
    
    /// Maps a SwissEphemeris Aspect to our AspectType
    private func mapAspect(_ aspect: Aspect) -> AspectType {
        switch aspect {
        case .conjunction(_): return .conjunction
        case .sextile(_): return .sextile
        case .square(_): return .square
        case .trine(_): return .trine
        case .opposition(_): return .opposition
        }
    }
    
    /// Determines which house a planet falls in based on house cusp longitudes
    private func calculateHouse(longitude: Double, cusps: [Double]) -> Int {
        for i in 0..<12 {
            let nextIndex = (i + 1) % 12
            let cuspStart = cusps[i]
            let cuspEnd = cusps[nextIndex]
            
            if cuspStart <= cuspEnd {
                // Normal case
                if longitude >= cuspStart && longitude < cuspEnd {
                    return i + 1
                }
            } else {
                // Wraps around 360°/0°
                if longitude >= cuspStart || longitude < cuspEnd {
                    return i + 1
                }
            }
        }
        return 1 // fallback
    }
    
    /// Extracts all 12 house cusp values from HouseCusps
    private func allHouseCuspValues(_ houses: HouseCusps) -> [Double] {
        return [
            houses.first.tropical.value,
            houses.second.tropical.value,
            houses.third.tropical.value,
            houses.fourth.tropical.value,
            houses.fifth.tropical.value,
            houses.sixth.tropical.value,
            houses.seventh.tropical.value,
            houses.eighth.tropical.value,
            houses.ninth.tropical.value,
            houses.tenth.tropical.value,
            houses.eleventh.tropical.value,
            houses.twelfth.tropical.value,
        ]
    }
    
    /// Turkish planet names
    private func turkishPlanetName(_ planet: Planet) -> String {
        switch planet {
        case .sun: return "Güneş"
        case .moon: return "Ay"
        case .mercury: return "Merkür"
        case .venus: return "Venüs"
        case .mars: return "Mars"
        case .jupiter: return "Jüpiter"
        case .saturn: return "Satürn"
        case .uranus: return "Uranüs"
        case .neptune: return "Neptün"
        case .pluto: return "Plüton"
        }
    }
}

// MARK: - Models

struct PlanetPosition {
    let planet: Planet
    let longitude: Double // degrees 0-360
    let sign: Zodiac
    let degree: Double // degree within sign (0-30)
    let minute: Double
    
    /// Turkish zodiac sign name
    var turkishSign: String {
        switch sign {
        case .aries: return "Koç"
        case .taurus: return "Boğa"
        case .gemini: return "İkizler"
        case .cancer: return "Yengeç"
        case .leo: return "Aslan"
        case .virgo: return "Başak"
        case .libra: return "Terazi"
        case .scorpio: return "Akrep"
        case .sagittarius: return "Yay"
        case .capricorn: return "Oğlak"
        case .aquarius: return "Kova"
        case .pisces: return "Balık"
        }
    }
    
    /// Formatted position string, e.g. "15° Koç 23'"
    var formatted: String {
        "\(Int(degree))° \(turkishSign) \(Int(minute))'"
    }
}
