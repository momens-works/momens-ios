import Foundation

enum AppConfig {
    static let baseURL: String = {
        guard
            let value = Bundle.main.object(forInfoDictionaryKey: "APIBaseURL") as? String,
            !value.isEmpty
        else {
            fatalError("APIBaseURL이 비어 있습니다. Config/Secrets.xcconfig의 API_BASE_URL을 설정하세요.")
        }
        return value
    }()

    nonisolated static let requestTimeout: TimeInterval = 10
}
