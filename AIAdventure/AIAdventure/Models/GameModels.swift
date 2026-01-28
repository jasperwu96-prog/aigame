import Foundation

struct Choice: Identifiable {
    let id = UUID()
    let text: String
    let consequence: String
}

struct GameScene: Identifiable {
    let id = UUID()
    let narrative: String
    let choices: [Choice]
}

struct PlayerChoice {
    let sceneNumber: Int
    let choiceText: String
    let consequence: String
}

enum GamePhase: Equatable {
    case welcome
    case apiKeySetup
    case nameEntry
    case playing
    case summary
    case continuing
    case loading
}
