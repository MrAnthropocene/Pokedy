//
//  FavoritesManager.swift
//  Pokedy
//
//  Created by Saul Herrera on 6/18/26.
//

import Foundation
internal import Combine

class FavoritesManager: ObservableObject {
    @Published var favoritePokemon: Set<String> = [] {
        didSet { UserDefaults.standard.set(Array(favoritePokemon), forKey: "favorites_key") }
    }
    init() {
        if let data = UserDefaults.standard.array(forKey: "favorites_key") as? [String] {
            self.favoritePokemon = Set(data)
        }
    }
    func toggleFavorite(_ name: String) {
        if favoritePokemon.contains(name) { favoritePokemon.remove(name) }
        else { favoritePokemon.insert(name) }
    }
}
