//
//  PokemonViewModel.swift
//  Pokedy
//
//  Created by Saul Herrera on 6/14/26.
//

import Foundation
internal import Combine

class PokemonViewModel: ObservableObject {
    @Published var pokemonList: [PokemonRef] = []
    
    private var allPokemonCache: [PokemonRef] = []
    
    @MainActor
    func loadAll() async {
        guard let url = URL(string: "https://pokeapi.co/api/v2/pokemon?limit=2000") else { return }
        
        if let (data, _) = try? await URLSession.shared.data(from: url),
           let response = try? JSONDecoder().decode(PokemonResponse.self, from: data) {
            self.pokemonList = response.results
            self.allPokemonCache = response.results // save cache
        }
    }
    
    @MainActor
    func filterByType(_ type: String) async {

        if type == "all" {
            self.pokemonList = self.allPokemonCache
            return
        }
        
        guard let url = URL(string: "https://pokeapi.co/api/v2/type/\(type)") else { return }
        
        if let (data, _) = try? await URLSession.shared.data(from: url),
           let response = try? JSONDecoder().decode(TypeFilterResponse.self, from: data) {
            self.pokemonList = response.pokemon.map { $0.pokemon }
        }
    }
}
