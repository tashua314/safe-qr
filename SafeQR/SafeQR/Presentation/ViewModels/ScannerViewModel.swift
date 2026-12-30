import Combine
import Foundation

/// 評価を完了し、必要な開封確認を通した後だけスキャン先への通信を許可する。
class ScannerViewModel: ObservableObject {
    @Published private(set) var scanStatus: ScanStatus = .ready
    @Published private(set) var detectedQRCode: String?
    @Published private(set) var evaluationResult: URLEvaluationResult?
    @Published private(set) var urlToOpen: String?
    @Published private(set) var errorMessage: String?
    @Published private(set) var historyWarning: String?
    @Published var isLightEnabled = false

    private let qrProcessor: QRCodeProcessorProtocol
    private let urlEvaluator: URLEvaluationServiceProtocol
    private let historyRepository: HistoryRepositoryProtocol
    private let settings: SettingsStore
    private let metrics: UsageMetrics
    private let titleFetcher: HtmlTitleFetcherProtocol
    private var activeEvaluationID: UUID?
    private var recordOnEvaluation = true
    private var titleRequests: [String: UUID] = [:]

    init(
        qrProcessor: QRCodeProcessorProtocol,
        urlEvaluator: URLEvaluationServiceProtocol,
        historyRepository: HistoryRepositoryProtocol,
        titleFetcher: HtmlTitleFetcherProtocol,
        settings: SettingsStore = .shared,
        metrics: UsageMetrics = .shared
    ) {
        self.qrProcessor = qrProcessor
        self.urlEvaluator = urlEvaluator
        self.historyRepository = historyRepository
        self.titleFetcher = titleFetcher
        self.settings = settings
        self.metrics = metrics
    }

    func processDetectedQRCode(_ qrCode: String) {
        beginEvaluation(qrCode, recordOnEvaluation: true)
    }

    func processHistoryURL(_ url: String) {
        beginEvaluation(url, recordOnEvaluation: false)
    }

    func toggleLight() {
        isLightEnabled.toggle()
        qrProcessor.setLightEnabled(isLightEnabled)
    }

    func resetScan() {
        activeEvaluationID = nil
        evaluationResult = nil
        urlToOpen = nil
        errorMessage = nil
        detectedQRCode = nil
        scanStatus = .ready
        qrProcessor.resetProcessedURLs()
    }

    func isCurrent(_ result: URLEvaluationResult) -> Bool {
        activeEvaluationID == result.id && evaluationResult?.id == result.id
    }

    func decide(_ decision: LinkDecision, for result: URLEvaluationResult) {
        guard isCurrent(result) else { return }
        switch decision {
        case .open: approve(result)
        case .decline: cancel(result)
        case .dismiss: resetScan()
        }
    }

    func cancel(_ result: URLEvaluationResult) {
        guard isCurrent(result) else { return }
        if result.hasWarning { metrics.record(.declined) }
        resetScan()
    }

    func approve(_ result: URLEvaluationResult) {
        guard isCurrent(result) else { return }
        // 決定を先に消費する。遅延コールバックや連打で通信と開封許可を重複させない。
        activeEvaluationID = nil
        evaluationResult = nil
        scanStatus = .opening
        if result.hasWarning { metrics.record(.accepted) }
        if historyWarning == nil {
            do {
                try historyRepository.recordOpening(url: result.url)
                if settings.fetchHomepageTitles, !result.hasWarning, Self.isHomepage(result.url) {
                    fetchApprovedTitle(for: result.url)
                }
            } catch {
                historyWriteFailed(error)
            }
        }
        urlToOpen = result.url
    }

    private func beginEvaluation(_ value: String, recordOnEvaluation: Bool) {
        guard scanStatus == .ready else { return }
        self.recordOnEvaluation = recordOnEvaluation
        detectedQRCode = value
        scanStatus = .processing
        switch qrProcessor.validateQRCode(value) {
        case let .valid(url):
            if recordOnEvaluation { metrics.record(.started) }
            let identifier = UUID()
            activeEvaluationID = identifier
            urlEvaluator.evaluateComplete(url: url) { [weak self] result in
                DispatchQueue.main.async {
                    self?.finishEvaluation(url: url, id: identifier, result: result)
                }
            }
        case let .invalid(error):
            errorMessage = error.localizedDescription
            scanStatus = .error
        case .duplicate:
            resetScan()
        }
    }

    private func finishEvaluation(url: String, id: UUID, result: EnhancedUrlRiskEvaluator.EvaluationResult) {
        guard activeEvaluationID == id, scanStatus == .processing else { return }
        let finalResult = URLEvaluationResult(
            id: id,
            url: url,
            safetyLevel: result.finalSafetyLevel,
            evaluationMethod: mapEvaluationMethod(result.evaluationMethod),
            responseTime: result.responseTime,
            detectedIssues: extractDetectedIssues(result, url: url),
            googleThreats: result.apiResult?.detectedThreats ?? [],
            confirmEveryLink: settings.confirmEveryLink
        )
        if recordOnEvaluation { metrics.record(.completed) }
        switch finalResult.evaluationMethod {
        case .hybrid: metrics.record(.verified)
        case .fallback: metrics.record(result.apiResult?.cacheHit == true ? .cached : .unverified)
        case .cached: metrics.record(.cached)
        case .local: break
        }
        do {
            try historyRepository.saveEvaluation(finalResult, isScan: recordOnEvaluation)
            historyWarning = nil
        } catch {
            historyWriteFailed(error)
        }
        scanStatus = .evaluated
        evaluationResult = finalResult
    }

    private func historyWriteFailed(_ error: Error) {
        AppLog.error(.historySaveFailed, code: (error as NSError).code)
        historyWarning = "履歴を保存できません。読み取りは続けられます。"
    }

    static func isHomepage(_ value: String) -> Bool {
        guard let parts = URLComponents(string: value), parts.scheme?.lowercased() == "https",
              let host = parts.host, !host.isEmpty, parts.port == nil, parts.user == nil, parts.password == nil,
              parts.query == nil, parts.fragment == nil else { return false }
        return ["", "/"].contains(parts.percentEncodedPath)
    }

    private func fetchApprovedTitle(for url: String) {
        let identifier = UUID()
        titleRequests[url] = identifier
        titleFetcher.fetchTitle(from: url) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self, self.titleRequests[url] == identifier else { return }
                self.titleRequests.removeValue(forKey: url)
                if self.settings.fetchHomepageTitles, case let .success(title) = result {
                    do {
                        try self.historyRepository.updateTitle(url: url, title: title)
                    } catch {
                        self.historyWriteFailed(error)
                    }
                }
            }
        }
    }

    private func mapEvaluationMethod(_ method: EnhancedUrlRiskEvaluator.EvaluationResult.EvaluationMethod) -> EvaluationMethod {
        switch method {
        case .localOnly: return .local
        case .hybridImmediate: return .hybrid
        case .hybridCached: return .cached
        case .localFallback: return .fallback
        }
    }

    private func extractDetectedIssues(_ result: EnhancedUrlRiskEvaluator.EvaluationResult, url: String) -> [String] {
        var issues = UrlRiskEvaluator().evaluateWithDetails(url: url).detectedIssues.map { issue in
            var text = "\(issue.category.emoji) \(issue.category.displayName): \(issue.description)"
            if let details = issue.details { text += "\n・\(details)" }
            return text
        }
        if let apiResult = result.apiResult {
            if apiResult.verificationStatus == .unrecognizedThreats {
                issues.append("外部チェックに未対応の脅威情報が含まれています（安全性は未確認）")
            }
            issues += apiResult.detectedThreats.map { "API検出: \($0.rawValue)" }
        } else if result.evaluationMethod == .localFallback {
            issues.append("外部チェックを完了できませんでした（ローカル評価のみ）")
        }
        return issues
    }
}

enum LinkDecision {
    case open, decline, dismiss
}

enum ScanStatus {
    case ready, processing, evaluated, opening, error
}

struct URLEvaluationResult {
    let id: UUID
    let url: String
    let safetyLevel: SafetyLevel
    let evaluationMethod: EvaluationMethod
    let responseTime: Double
    let detectedIssues: [String]
    let googleThreats: [SafeBrowsingAPIClient.ThreatType]

    let confirmEveryLink: Bool

    var requiresConfirmation: Bool {
        hasWarning || confirmEveryLink
    }

    var hasWarning: Bool {
        safetyLevel != .safe || evaluationMethod == .fallback
    }
}

enum EvaluationMethod {
    case local, hybrid, cached, fallback

    var verification: ScanRecord.Verification {
        switch self {
        case .local: return .local
        case .hybrid: return .checked
        case .cached: return .cached
        case .fallback: return .unverified
        }
    }
}

enum QRProcessingResult {
    case success(String)
    case failure(QRProcessingError)
}

enum QRProcessingError: LocalizedError {
    case invalidFormat, unsupportedScheme, malformed

    var errorDescription: String? {
        switch self {
        case .invalidFormat: return "QRコードの形式が無効です"
        case .unsupportedScheme: return "サポートされていないURLです"
        case .malformed: return "URLの形式が正しくありません"
        }
    }
}
