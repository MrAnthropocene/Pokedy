//
//  PokemonListView.swift
//  Pokedy
//
//  Created by Saul Herrera on 6/14/26.
//

import SwiftUI

struct PokemonListView: View {
    @StateObject private var viewModel = PokemonViewModel()
    @StateObject private var favorites = FavoritesManager()
    @State private var searchText = ""
    @State private var selectedType = "all"
    
    let pokemonTypes = ["all", "normal", "fire", "water", "grass", "electric", "ice", "fighting", "poison", "ground", "flying", "psychic", "bug", "rock", "ghost", "dragon", "dark", "steel", "fairy"]
    
    var filteredPokemon: [PokemonRef] {
        if searchText.isEmpty {
            return viewModel.pokemonList
        } else {
            return viewModel.pokemonList.filter { pokemon in
                pokemon.name.localizedCaseInsensitiveContains(searchText) ||
                String(pokemon.pokeID).contains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            List(filteredPokemon) { pokemon in
                NavigationLink(destination: PokemonDetailView(
                    pokemonId: pokemon.pokeID,
                    isOwned: false,
                    forceShiny: false,
                    pokemonRef: pokemon
                ).environmentObject(favorites)) {
                    PokemonRowView(pokemon: pokemon)
                }
            }
            .listStyle(.plain)
            .navigationTitle("Pokedy")
            .searchable(text: $searchText, prompt: "Search")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        ForEach(pokemonTypes, id: \.self) { type in
                            Button(action: {
                                selectedType = type
                                Task { await viewModel.filterByType(type) }
                            }) {
                                if selectedType == type {
                                    Label(type == "all" ? "All Types" : type.capitalized, systemImage: "checkmark")
                                } else {
                                    Text(type == "all" ? "All Types" : type.capitalized)
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .font(.title2)
                            .foregroundColor(selectedType == "all" ? .gray : Color.colorForType(selectedType))
                    }
                }
            }
            .task {
                if viewModel.pokemonList.isEmpty {
                    await viewModel.loadAll()
                }
            }
        }
    }
}
