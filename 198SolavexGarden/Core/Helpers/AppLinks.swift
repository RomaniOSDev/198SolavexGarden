import Foundation
import UIKit

enum AppLinks {
    case privacyPolicy
    case termsOfService

    var urlString: String {
        switch self {
        case .privacyPolicy:
            return "https://solavex198garden.site/privacy/226"
        case .termsOfService:
            return "https://solavex198garden.site/terms/226"
        }
    }

    var url: URL? {
        URL(string: urlString)
    }

    static func open(_ link: AppLinks) {
        guard let url = link.url else { return }
        UIApplication.shared.open(url)
    }
}
