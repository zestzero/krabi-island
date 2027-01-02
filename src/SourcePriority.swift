import Foundation
import Observation

enum IslandSource {
    static let music = "music"
    static let defaultOrder = ["music", "chatgpt", "orca", "cursor"]
    static let pluginIDs = ["chatgpt", "orca", "cursor"]

    static func displayName(_ id: String) -> String {
        switch id {
        case music: return "Music"
        case "chatgpt": return "ChatGPT"
        case "orca": return "Orca"
        case "cursor": return "Cursor"
        default: return id
        }
    }
}

enum FeaturedSource: Equatable {
    case none
    case music
    case plugin(String)

    var debugName: String {
        switch self {
        case .none: return "none"
        case .music: return "music"
        case .plugin(let id): return id
        }
    }
}

enum SourcePriority {
    static let key = "island.sourcePriority"

    static func sanitized(_ ids: [String]?) -> [String] {
        var seen = Set<String>()
        var next: [String] = []
        for id in ids ?? [] where IslandSource.defaultOrder.contains(id) && seen.insert(id).inserted {
            next.append(id)
        }
        for id in IslandSource.defaultOrder where seen.insert(id).inserted {
            next.append(id)
        }
        return next
    }

    static func registerDefaults(in defaults: UserDefaults) {
        defaults.register(defaults: [key: IslandSource.defaultOrder])
    }

    static func load(from defaults: UserDefaults) -> [String] {
        sanitized(defaults.stringArray(forKey: key))
    }

    static func save(_ ids: [String], in defaults: UserDefaults) {
        defaults.set(sanitized(ids), forKey: key)
    }
}

enum WinnerSelection {
    static func featured(
        order: [String],
        musicPlaying: Bool,
        plugins: [(id: String, enabled: Bool, active: Bool)]
    ) -> FeaturedSource {
        let byID = Dictionary(uniqueKeysWithValues: plugins.map { ($0.id, $0) })
        for id in SourcePriority.sanitized(order) {
            if id == IslandSource.music {
                if musicPlaying { return .music }
                continue
            }
            guard let plugin = byID[id], plugin.enabled, plugin.active else { continue }
            return .plugin(id)
        }
        return .none
    }
}

enum LoadingEffect: String, CaseIterable {
    case icon
    case expandedBorder

    static let key = "island.loadingEffect"
}

@MainActor @Observable
final class SettingsStore {
    static let shared = SettingsStore()

    private let defaults: UserDefaults
    var sourceOrder: [String]
    private(set) var loadingEffects: Set<LoadingEffect>

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        SourcePriority.registerDefaults(in: defaults)
        sourceOrder = SourcePriority.load(from: defaults)
        if let stored = defaults.stringArray(forKey: LoadingEffect.key) {
            let effects = stored.compactMap(LoadingEffect.init(rawValue:))
            loadingEffects = effects.count == stored.count ? Set(effects) : [.icon]
        } else if let stored = defaults.string(forKey: LoadingEffect.key),
                  let effect = LoadingEffect(rawValue: stored) {
            loadingEffects = [effect]
        } else {
            loadingEffects = [.icon]
        }
    }

    func setLoadingEffect(_ effect: LoadingEffect, enabled: Bool) {
        if enabled {
            loadingEffects.insert(effect)
        } else {
            loadingEffects.remove(effect)
        }
        let stored = LoadingEffect.allCases.filter { loadingEffects.contains($0) }.map(\.rawValue)
        defaults.set(stored, forKey: LoadingEffect.key)
    }

    func setOrder(_ ids: [String]) {
        sourceOrder = SourcePriority.sanitized(ids)
        SourcePriority.save(sourceOrder, in: defaults)
    }

    func move(from offsets: IndexSet, to destination: Int) {
        var next = sourceOrder
        let moving = offsets.sorted().map { next[$0] }
        for index in offsets.sorted(by: >) { next.remove(at: index) }
        let dest = destination - offsets.filter { $0 < destination }.count
        next.insert(contentsOf: moving, at: max(0, min(dest, next.count)))
        setOrder(next)
    }

    func moveUp(_ id: String) {
        guard let index = sourceOrder.firstIndex(of: id), index > 0 else { return }
        var next = sourceOrder
        next.swapAt(index, index - 1)
        setOrder(next)
    }

    func moveDown(_ id: String) {
        guard let index = sourceOrder.firstIndex(of: id), index < sourceOrder.count - 1 else { return }
        var next = sourceOrder
        next.swapAt(index, index + 1)
        setOrder(next)
    }
}
