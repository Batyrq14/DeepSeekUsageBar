import Foundation
import Combine

@MainActor
final class DeepSeekService: ObservableObject {
    @Published var balance: BalanceInfo?
    @Published var isAvailable: Bool = true
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var lastUpdated: Date?

    private let baseURL = "https://api.deepseek.com"
    private var pollTimer: Timer?

    var hasAPIKey: Bool {
        guard let key = KeychainHelper.load(for: KeychainHelper.apiKeyAccount) else { return false }
        return !key.isEmpty
    }

    func startPolling(interval: TimeInterval = 300) {
        fetchBalance()
        pollTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.fetchBalance() }
        }
    }

    func stopPolling() {
        pollTimer?.invalidate()
        pollTimer = nil
    }

    func fetchBalance() {
        guard let key = KeychainHelper.load(for: KeychainHelper.apiKeyAccount), !key.isEmpty else {
            errorMessage = "No API key — click to set one"
            return
        }

        isLoading = true
        errorMessage = nil

        Task {
            do {
                var request = URLRequest(url: URL(string: "\(baseURL)/user/balance")!)
                request.httpMethod = "GET"
                request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
                request.timeoutInterval = 10

                let (data, response) = try await URLSession.shared.data(for: request)

                guard let http = response as? HTTPURLResponse else {
                    throw URLError(.badServerResponse)
                }

                switch http.statusCode {
                case 200:
                    let decoded = try JSONDecoder().decode(BalanceResponse.self, from: data)
                    self.isAvailable = decoded.isAvailable
                    self.balance = decoded.balanceInfos.first
                    self.lastUpdated = Date()
                    self.errorMessage = nil
                case 401:
                    self.errorMessage = "Invalid API key"
                default:
                    self.errorMessage = "Server error (\(http.statusCode))"
                }
            } catch {
                self.errorMessage = error.localizedDescription
            }
            self.isLoading = false
        }
    }

    func saveAPIKey(_ key: String) {
        KeychainHelper.save(key, for: KeychainHelper.apiKeyAccount)
        fetchBalance()
    }

    func clearAPIKey() {
        KeychainHelper.delete(for: KeychainHelper.apiKeyAccount)
        balance = nil
        errorMessage = "No API key — click to set one"
    }
}
