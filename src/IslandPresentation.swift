import Foundation

enum IslandChromeMode: String, CaseIterable {
    case compact, peek, expanded
}

enum LoadingCue: Equatable {
    case none
    case compactStatic
    case compactPulse
    case expandedSteady
    case expandedTraveling
}

struct IslandChrome: Equatable {
    var shadowOpacity: Double
    var shadowRadius: Double
    var shadowY: Double
    var hairlineOpacity: Double
}

enum IslandPresentation {
    static func loadingCue(
        mode: IslandChromeMode,
        effects: Set<LoadingEffect>,
        featuredPlugin: PluginSnapshot?,
        reduceMotion: Bool
    ) -> LoadingCue {
        guard let featuredPlugin, featuredPlugin.enabled, featuredPlugin.phase.isActive else {
            return .none
        }
        switch mode {
        case .compact:
            return effects.contains(.icon) && featuredPlugin.phase == .busy && !reduceMotion
                ? .compactPulse : .compactStatic
        case .expanded where effects.contains(.expandedBorder) && featuredPlugin.phase == .busy:
            return reduceMotion ? .expandedSteady : .expandedTraveling
        case .peek, .expanded:
            return .none
        }
    }

    static func chrome(for mode: IslandChromeMode) -> IslandChrome {
        switch mode {
        case .compact:
            return IslandChrome(shadowOpacity: 0, shadowRadius: 8, shadowY: 3, hairlineOpacity: 0)
        case .peek, .expanded:
            return IslandChrome(shadowOpacity: 0.42, shadowRadius: 26, shadowY: 12, hairlineOpacity: 0.07)
        }
    }
}
