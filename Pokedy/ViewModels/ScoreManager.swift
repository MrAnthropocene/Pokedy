//
//  ScoreManager.swift
//  Pokedy
//
//  Created by Saul Herrera on 6/15/26.
//

import Foundation
internal import Combine

@MainActor
class ScoreManager: ObservableObject {
    
    @Published var score: Int = 0 {
        didSet {
            UserDefaults.standard.set(score, forKey: "pokedex_score_key")
        }
    }
    
    init() {
        self.score = UserDefaults.standard.integer(forKey: "pokedex_score_key")
    }
    
    func addPoints(_ points: Int) {
        score += points
    }
    
    func subtractPoints(_ points: Int) {
        if score >= points {
            score -= points
        }
    }
}
