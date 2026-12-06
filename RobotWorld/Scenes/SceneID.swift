/// Every screen in the game. Add a case here, then handle it in `SceneFactory`.
enum SceneID: String, CaseIterable {
    case title
    case forestClearing
    /// Stand-ins for places that have no scene yet. Replace in `SceneFactory` when built.
    case cave
    case stream
    case placeholder

    var displayName: String {
        switch self {
        case .title: return "Robot World"
        case .forestClearing: return "Forest Clearing"
        case .cave: return "Cave"
        case .stream: return "Stream"
        case .placeholder: return "Placeholder"
        }
    }
}
