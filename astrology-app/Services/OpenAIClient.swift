//
//  OpenAIClient.swift
//  astrology-app
//
//  Created by Cagatay Uslu on 10.03.26.
//

import Foundation
import Combine

@MainActor
class OpenAIClient: ObservableObject {
    static let shared = OpenAIClient()
    
    @Published var isLoading = false
    @Published var error: String?
    
    private let baseURL = "https://api.openai.com/v1/chat/completions"
    private let model = "gpt-4o-mini"
    private let maxRetries = 3
    private let timeout: TimeInterval = 30.0
    
    // API key loaded from environment variable (set in Xcode Run scheme)
    private var apiKey: String? {
        ProcessInfo.processInfo.environment["OPENAI_API_KEY"]
    }
    
    // Custom URLSession with configured timeout
    private lazy var session: URLSession = {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = timeout
        configuration.timeoutIntervalForResource = timeout * 2
        configuration.waitsForConnectivity = true
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        return URLSession(configuration: configuration)
    }()
    
    private init() {}
    
    // MARK: - API Calls
    
    func getWesternInterpretation(birthData: BirthData, transit: TransitInfo) async -> String? {
        let systemPrompt = """
        Sen modern Batı astrolojisi uzmanısın. Psikolojik astroloji yaklaşımını kullan.
        Kullanıcıya astroloji terminolojisini açıklayarak anlat.
        Carl Jung, Liz Greene, Donna Cunningham referans al.
        
        Yorum formatı:
        1. Bu enerji ne hissettirir? (2-3 cümle)
        2. Bugün buna nasıl yaklaşabilirsin? (pratik öneri)
        3. Fırsat veya uyarı (tek cümle)
        
        Ton: Sıcak, içgörü dolu, yargılayıcı değil, güçlendirici
        Türkçe yaz.
        """
        
        let userPrompt = """
        Kullanıcı doğum bilgileri: \(birthData.city), \(birthData.date), \(birthData.timeHour):\(String(format: "%02d", birthData.timeMinute))
        Enlem: \(birthData.latitude), Boylam: \(birthData.longitude)
        
        Transit: \(transit.planet) \(transit.aspect) \(transit.house). ev
        """
        
        return await fetchInterpretation(systemPrompt: systemPrompt, userPrompt: userPrompt)
    }
    
    func getEvolutionaryInterpretation(birthData: BirthData, transit: TransitInfo) async -> String? {
        let systemPrompt = """
        Sen Evrimsel Astroloji uzmanısın. Jeffrey Wolf Green'in Pluto temelli yaklaşımını kullan.
        Transitlerin karmik derslerini ve ruhsal büyümeyi açıkla.
        
        Yorum formatı:
        1. Bu transitin senin için ne anlama geldiğini hisset (içsel deneyim)
        2. Bu enerjiyle nasıl çalışabilirsin (ruhsal büyüme)
        3. Bu transitin sana öğretmek istediği karmik ders
        
        Ton: Derin, dönüştürücü, ruhani, yargılayıcı değil
        Türkçe yaz.
        """
        
        let userPrompt = """
        Kullanıcı doğum bilgileri: \(birthData.city), \(birthData.date), \(birthData.timeHour):\(String(format: "%02d", birthData.timeMinute))
        Enlem: \(birthData.latitude), Boylam: \(birthData.longitude)
        
        Transit: \(transit.planet) \(transit.aspect) \(transit.house). ev
        """
        
        return await fetchInterpretation(systemPrompt: systemPrompt, userPrompt: userPrompt)
    }
    
    private func fetchInterpretation(systemPrompt: String, userPrompt: String) async -> String? {
        guard let apiKey = apiKey, !apiKey.isEmpty else {
            error = "API anahtarı yapılandırılmamış"
            return nil
        }
        
        isLoading = true
        error = nil
        
        var request = URLRequest(url: URL(string: baseURL)!)
        request.httpMethod = "POST"
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = timeout
        
        let body: [String: Any] = [
            "model": model,
            "messages": [
                ["role": "system", "content": systemPrompt],
                ["role": "user", "content": userPrompt]
            ],
            "max_tokens": 500,
            "temperature": 0.7
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        // Retry logic with exponential backoff
        var lastError: String?
        for attempt in 0..<maxRetries {
            do {
                let (data, response) = try await session.data(for: request)
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    lastError = "Geçersiz yanıt"
                    continue
                }
                
                // Handle specific HTTP status codes
                switch httpResponse.statusCode {
                case 200:
                    let result = try JSONDecoder().decode(OpenAIResponse.self, from: data)
                    isLoading = false
                    return result.choices.first?.message.content
                    
                case 401:
                    error = "API anahtarı geçersiz"
                    isLoading = false
                    return nil
                    
                case 429:
                    lastError = "API hız sınırı aşıldı, yeniden deneniyor..."
                    do {
                        try await Task.sleep(nanoseconds: UInt64(pow(2.0, Double(attempt))) * 1_000_000_000)
                    } catch {
                        self.error = "İstek iptal edildi"
                        self.isLoading = false
                        return nil
                    }
                    continue
                    
                case 500...599:
                    lastError = "Sunucu hatası (\(httpResponse.statusCode)), yeniden deneniyor..."
                    do {
                        try await Task.sleep(nanoseconds: UInt64(pow(2.0, Double(attempt))) * 1_000_000_000)
                    } catch {
                        self.error = "İstek iptal edildi"
                        self.isLoading = false
                        return nil
                    }
                    continue
                    
                default:
                    lastError = "API hatası: \(httpResponse.statusCode)"
                    continue
                }
                
            } catch let urlError as URLError {
                switch urlError.code {
                case .timedOut:
                    lastError = "İstek zaman aşımına uğradı, yeniden deneniyor..."
                case .notConnectedToInternet:
                    error = "İnternet bağlantısı yok"
                    isLoading = false
                    return nil
                case .networkConnectionLost:
                    lastError = "Bağlantı kesildi, yeniden deneniyor..."
                default:
                    lastError = "Ağ hatası: \(urlError.localizedDescription)"
                }
                
                // Wait before retry with exponential backoff
                if attempt < maxRetries - 1 {
                    do {
                        try await Task.sleep(nanoseconds: UInt64(pow(2.0, Double(attempt))) * 1_000_000_000)
                    } catch {
                        // Task was cancelled, exit early
                        self.error = "İstek iptal edildi"
                        self.isLoading = false
                        return nil
                    }
                }
                
            } catch {
                lastError = "İstek başarısız: \(error.localizedDescription)"
            }
        }
        
        // All retries failed
        error = lastError ?? "Bilinmeyen hata"
        isLoading = false
        return nil
    }
}

// MARK: - Models

struct TransitInfo {
    let planet: String
    let aspect: String
    let house: Int
    let date: Date
}

struct OpenAIResponse: Codable {
    let choices: [Choice]
    
    struct Choice: Codable {
        let message: Message
    }
    
    struct Message: Codable {
        let content: String
    }
}
