import Foundation
import SwiftUI

class GameManager: ObservableObject {
    @Published var playerName: String = ""
    @Published var currentPhase: GamePhase = .welcome
    @Published var currentScene: GameScene?
    @Published var sceneNumber: Int = 0
    @Published var playerChoices: [PlayerChoice] = []
    @Published var chapterNumber: Int = 1

    private let scenesPerChapter = 5

    // Story templates for generating dynamic content
    private let storyBeginnings = [
        "You find yourself at the edge of a dark forest. The wind whispers secrets through the ancient trees.",
        "A mysterious letter arrives at midnight. The seal bears a symbol you've never seen before.",
        "The last train of the night pulls into an empty station. You're the only passenger.",
        "An old map falls from a forgotten book. It shows a path that shouldn't exist.",
        "The mirror in the antique shop reflects something that isn't there."
    ]

    private let storyMiddles = [
        "A stranger approaches with an urgent warning.",
        "The ground beneath you begins to shift.",
        "A door appears where there was only wall before.",
        "Time seems to slow as reality bends around you.",
        "Whispers echo from an impossible direction.",
        "The shadows move with purpose.",
        "A familiar face appears in an unfamiliar place.",
        "The path splits into directions that defy logic."
    ]

    private let choiceTemplates: [[String]] = [
        ["Investigate the sound", "Remain perfectly still", "Call out into the darkness", "Turn back the way you came"],
        ["Trust the stranger", "Demand proof of their claims", "Offer to help them instead", "Slip away unnoticed"],
        ["Open the mysterious door", "Search for another way", "Listen for clues", "Mark this place and continue"],
        ["Follow the light", "Embrace the darkness", "Find the middle path", "Create your own way"],
        ["Speak the truth", "Keep your secrets", "Ask a question first", "Change the subject"],
        ["Accept the gift", "Politely decline", "Ask what it costs", "Offer something in return"],
        ["Move quickly", "Proceed with caution", "Wait and observe", "Find higher ground"],
        ["Face your fear", "Find an ally", "Seek knowledge first", "Trust your instincts"]
    ]

    private let consequences = [
        "Your choice echoes through the fabric of this world.",
        "Something shifts in response to your decision.",
        "The path ahead transforms before your eyes.",
        "Your resolve strengthens with each step forward.",
        "New possibilities emerge from the shadows.",
        "The world acknowledges your presence.",
        "Destiny takes note of your actions.",
        "The story rewrites itself around you."
    ]

    func startGame() {
        currentPhase = .nameEntry
    }

    func beginAdventure() {
        sceneNumber = 0
        playerChoices = []
        generateNextScene()
        currentPhase = .playing
    }

    func continueAfterSummary() {
        chapterNumber += 1
        sceneNumber = 0
        playerChoices = []
        generateNextScene()
        currentPhase = .continuing
    }

    func makeChoice(_ choice: Choice) {
        let playerChoice = PlayerChoice(
            sceneNumber: sceneNumber,
            choiceText: choice.text,
            consequence: choice.consequence
        )
        playerChoices.append(playerChoice)
        sceneNumber += 1

        if sceneNumber >= scenesPerChapter {
            currentPhase = .summary
        } else {
            generateNextScene()
        }
    }

    func generateNextScene() {
        let narrative = generateNarrative()
        let choices = generateChoices()
        currentScene = GameScene(narrative: narrative, choices: choices)
    }

    private func generateNarrative() -> String {
        let playerRef = playerName.isEmpty ? "Traveler" : playerName

        if sceneNumber == 0 && chapterNumber == 1 {
            let beginning = storyBeginnings.randomElement() ?? storyBeginnings[0]
            return "\(playerRef), \(beginning.lowercased())"
        } else if sceneNumber == 0 {
            return "\(playerRef), chapter \(chapterNumber) of your journey begins. \(storyMiddles.randomElement() ?? "")"
        } else {
            let middle = storyMiddles.randomElement() ?? storyMiddles[0]
            return middle
        }
    }

    private func generateChoices() -> [Choice] {
        let template = choiceTemplates.randomElement() ?? choiceTemplates[0]
        return template.map { text in
            Choice(
                text: text,
                consequence: consequences.randomElement() ?? consequences[0]
            )
        }
    }

    func resetGame() {
        playerName = ""
        currentPhase = .welcome
        currentScene = nil
        sceneNumber = 0
        playerChoices = []
        chapterNumber = 1
    }
}
