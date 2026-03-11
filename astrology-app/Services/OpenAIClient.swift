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
    
    private let baseURL = "https://api.openai.com/v1/responses"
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
            error = "API key not configured"
            return nil
        }
        
        isLoading = true
        error = nil
        
        var request = URLRequest(url: URL(string: baseURL)!)
        request.httpMethod = "POST"
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = timeout
        
        // Using Responses API format
        let body: [String: Any] = [
            "model": model,
            "instructions": systemPrompt,
            "input": userPrompt,
            "max_output_tokens": 500,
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
                    // Get text from output
                    if let firstOutput = result.output.first,
                       let textContent = firstOutput.content.first as? [String: Any],
                       let text = textContent["text"] as? String {
                        return text
                    }
                    return nil
                    
                case 401:
                    error = "Invalid API key"
                    isLoading = false
                    return nil
                    
                case 429:
                    lastError = "API rate limit exceeded, retrying..."
                    do {
                        try await Task.sleep(nanoseconds: UInt64(pow(2.0, Double(attempt))) * 1_000_000_000)
                    } catch {
                        self.error = "Request cancelled"
                        self.isLoading = false
                        return nil
                    }
                    continue
                    
                case 500...599:
                    lastError = "Server error (\(httpResponse.statusCode)), retrying..."
                    do {
                        try await Task.sleep(nanoseconds: UInt64(pow(2.0, Double(attempt))) * 1_000_000_000)
                    } catch {
                        self.error = "Request cancelled"
                        self.isLoading = false
                        return nil
                    }
                    continue
                    
                default:
                    // Print response for debugging
                    if let responseString = String(data: data, encoding: .utf8) {
                        print("API Response: \(responseString)")
                    }
                    lastError = "API error: \(httpResponse.statusCode)"
                    continue
                }
                
            } catch let urlError as URLError {
                switch urlError.code {
                case .timedOut:
                    lastError = "Request timed out, retrying..."
                case .notConnectedToInternet:
                    error = "No internet connection"
                    isLoading = false
                    return nil
                case .networkConnectionLost:
                    lastError = "Connection lost, retrying..."
                default:
                    lastError = "Network error: \(urlError.localizedDescription)"
                }
                
                // Wait before retry with exponential backoff
                if attempt < maxRetries - 1 {
                    do {
                        try await Task.sleep(nanoseconds: UInt64(pow(2.0, Double(attempt))) * 1_000_000_000)
                    } catch {
                        // Task was cancelled, exit early
                        self.error = "Request cancelled"
                        self.isLoading = false
                        return nil
                    }
                }
                
            } catch {
                lastError = "Request failed: \(error.localizedDescription)"
            }
        }
        
        // All retries failed
        error = lastError ?? "Unknown error"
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

// Responses API response model
struct OpenAIResponse: Codable {
    let id: String
    let object: String
    let created: Int
    let model: String
    let output: [OutputItem]
    let usage: Usage?
    
    struct OutputItem: Codable {
        let id: String
        let type: String
        let content: [ContentItem]
    }
    
    struct ContentItem: Codable {
        let type: String
        let text: String?
    }
    
    struct Usage: Codable {
        let inputTokens: Int
        let outputTokens: Int
        let totalTokens: Int
        
        enum CodingKeys: String, CodingKey {
            case inputTokens = "input_tokens"
            case outputTokens = "output_tokens"
            case totalTokens = "total_tokens"
        }
    }
}
