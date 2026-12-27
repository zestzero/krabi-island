import Foundation

enum IslandChromeMode: String {
    case compact, peek, expanded
}

struct IslandChrome: Equatable {
    var shadowOpacity: Double
    var shadowRadius: Double
    var shadowY: Double
    var hairlineOpacity: Double
}

enum IslandPresentation {
    static func chrome(for mode: IslandChromeMode) -> IslandChrome {
        switch mode {
        case .compact:
            return IslandChrome(shadowOpacity: 0, shadowRadius: 8, shadowY: 3, hairlineOpacity: 0)
        case .peek, .expanded:
            return IslandChrome(shadowOpacity: 0.42, shadowRadius: 26, shadowY: 12, hairlineOpacity: 0.07)
        }
    }
}
