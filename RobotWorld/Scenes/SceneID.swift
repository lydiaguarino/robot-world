/// Every screen in the game. Add a case here, then handle it in `SceneFactory`.
enum SceneID: String, CaseIterable {
    case title
    /// Stand-in for places that have no art yet. Remove once real scenes exist.
    case placeholder

    var displayName: String {
        switch self {
        case .title: return "Robot World"
        case .placeholder: return "Placeholder"
        }
    }
}
