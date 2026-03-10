//
//  CacheService.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import Foundation
import SwiftData

actor CacheService {
    static let shared = CacheService()
    
    private let cacheExpiration: TimeInterval = 24 * 60 * 60 // 24 hours
    
    private init() {}
    
    func getCachedTransit(for date: Date, planet: String, aspect: String, ekol: String, in context: ModelContext) -> CachedTransit? {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        
        // Fetch all and filter in memory (SwiftData predicate limitation workaround)
        var descriptor = FetchDescriptor<CachedTransit>()
        
        do {
            let results = try context.fetch(descriptor)
            return results.first { transit in
                calendar.isDate(transit.date, inSameDayAs: startOfDay) &&
                transit.planet == planet &&
                transit.aspect == aspect &&
                transit.ekol == ekol &&
                transit.expiresAt > Date()
            }
        } catch {
            print("Cache fetch error: \(error)")
            return nil
        }
    }
    
    func cacheTransit(_ transit: CachedTransit, in context: ModelContext) {
        let planet = transit.planet
        let aspect = transit.aspect
        let ekol = transit.ekol
        
        // Fetch all and filter in memory
        var descriptor = FetchDescriptor<CachedTransit>()
        
        do {
            let oldCache = try context.fetch(descriptor).filter { t in
                t.planet == planet && t.aspect == aspect && t.ekol == ekol
            }
            for item in oldCache {
                context.delete(item)
            }
        } catch {
            print("Cache cleanup error: \(error)")
        }
        
        context.insert(transit)
        
        do {
            try context.save()
        } catch {
            print("Cache save error: \(error)")
        }
    }
    
    func clearExpiredCache(in context: ModelContext) {
        let now = Date()
        
        var descriptor = FetchDescriptor<CachedTransit>()
        
        do {
            let expired = try context.fetch(descriptor).filter { $0.expiresAt <= now }
            for item in expired {
                context.delete(item)
            }
            try context.save()
        } catch {
            print("Expired cache cleanup error: \(error)")
        }
    }
    
    func createExpirationDate() -> Date {
        Date().addingTimeInterval(cacheExpiration)
    }
}
