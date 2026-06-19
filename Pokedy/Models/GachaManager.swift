import Foundation
import SwiftUI
internal import Combine

struct GachaEgg: Identifiable, Codable {
    let id: UUID
    let pokemonID: Int
    let isShiny: Bool
    let purchaseDate: Date
    let endDate: Date
    var isHatched: Bool = false
    

    var progress: Double {
        let totalDuration = endDate.timeIntervalSince(purchaseDate)
        let elapsed = Date().timeIntervalSince(purchaseDate)
        if totalDuration <= 0 { return 1.0 }

        return min(max(elapsed / totalDuration, 0.0), 1.0)
    }

    var isReady: Bool {
        return Date() >= endDate
    }
    

    var borderColor: Color {
        if isReady { return .green }

        let start = UIColor.yellow
        let end = UIColor.red

        var h1: CGFloat = 0, s1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
        var h2: CGFloat = 0, s2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
        start.getHue(&h1, saturation: &s1, brightness: &b1, alpha: &a1)
        end.getHue(&h2, saturation: &s2, brightness: &b2, alpha: &a2)

        // Handle hue wrap-around by taking the shortest path on the color wheel
        var dh = h2 - h1
        if dh > 0.5 { dh -= 1.0 }
        if dh < -0.5 { dh += 1.0 }

        let t = CGFloat(progress)
        let h = (h1 + dh * t).truncatingRemainder(dividingBy: 1.0)
        let s = s1 + (s2 - s1) * t
        let b = b1 + (b2 - b1) * t
        let a = a1 + (a2 - a1) * t

        return Color(UIColor(hue: h, saturation: s, brightness: b, alpha: a))
    }
}

@MainActor
class GachaManager: ObservableObject {
    @Published var myEggs: [GachaEgg] = [] {
        didSet { saveEggs() }
    }
    @Published var obtainedPokemonIDs: [Int] = [] {
        didSet { saveObtained() }
    }
    
    let eggCost = 5
    let duration: TimeInterval = 2 * 10 * 2 // change to test
    
    init() {
        loadEggs()
        loadObtained()
    }
    
    func buyEgg(scoreManager: ScoreManager, quantity: Int) {
        let totalCost = eggCost * quantity
        guard scoreManager.score >= totalCost else { return }
        
        scoreManager.score -= totalCost
        
        for _ in 0..<quantity {
            let randomID = Int.random(in: 1...1025)
            let isShiny = Int.random(in: 1...1000) <= 5
            let now = Date()
            let end = now.addingTimeInterval(duration)
            
            let newEgg = GachaEgg(id: UUID(), pokemonID: randomID, isShiny: isShiny, purchaseDate: now, endDate: end)
            myEggs.append(newEgg)
        }
    }
    
    func hatchEgg(at index: Int) {
        guard myEggs[index].isReady, !myEggs[index].isHatched else { return }
        myEggs[index].isHatched = true
        obtainedPokemonIDs.append(myEggs[index].pokemonID)
    }
    
    func clearHatchedEggs() {
    
        myEggs.removeAll { $0.isHatched }
    }
    
    // MARK: - Persistence
    private func saveEggs() {
        if let data = try? JSONEncoder().encode(myEggs) {
            UserDefaults.standard.set(data, forKey: "gacha_my_eggs")
        }
    }
    
    private func loadEggs() {
        if let data = UserDefaults.standard.data(forKey: "gacha_my_eggs"),
           let decoded = try? JSONDecoder().decode([GachaEgg].self, from: data) {
            self.myEggs = decoded
        }
    }
    
    private func saveObtained() {
        UserDefaults.standard.set(obtainedPokemonIDs, forKey: "gacha_obtained_pokemon")
    }
    
    private func loadObtained() {
        self.obtainedPokemonIDs = UserDefaults.standard.array(forKey: "gacha_obtained_pokemon") as? [Int] ?? []
    }
}

