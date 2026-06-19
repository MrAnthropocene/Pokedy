//
//  PokemonDetailView.swift
//  Pokedy
//
//  Created by Saul Herrera on 6/15/26.
//

import SwiftUI

struct PokemonDetailView: View {
    let pokemonId: Int
    let isOwned: Bool
    let forceShiny: Bool
    let pokemonRef: PokemonRef
    @State private var detail: PokemonDetail?
    @EnvironmentObject var favorites: FavoritesManager
    
    var primaryType: String {
        detail?.types.first?.type.name ?? "normal"
    }
    
    var body: some View {
        ScrollView {
            if let d = detail {
                VStack {
                    // MARK: - GACHA & OWNERSHIP BADGES
                    HStack(spacing: 12) {
                        if forceShiny {
                            Text("✨ SHINY ROLL ✨")
                                .font(.caption)
                                .bold()
                                .foregroundColor(.yellow)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.yellow.opacity(0.2))
                                .cornerRadius(20)
                        }
                        
                        if isOwned {
                            Text("🔒 In Collection")
                                .font(.caption)
                                .bold()
                                .foregroundColor(.green)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.green.opacity(0.2))
                                .cornerRadius(20)
                        }
                    }
                    .padding(.top, 10)
                    
                    // MARK: - CONDITIONALLY LOAD SHINY SPRITE
                    // Uses frontShiny if forceShiny is active, safely falling back to frontDefault
                    let spriteUrl = forceShiny ? (d.sprites.frontShiny ?? d.sprites.frontDefault ?? "") : (d.sprites.frontDefault ?? "")
                    
                    PokemonImage(url: spriteUrl)
                        .frame(width: 300, height: 300)
                        .background(Circle().fill(Color.gray.opacity(0.1)))
                    
                    Text(pokemonRef.name.capitalized)
                        .font(.title2.bold())
                        .foregroundColor(.white)
                    
                    // Basic Info
                    HStack(spacing: 40) {
                        VStack {
                            Text("\(Double(d.weight) / 10, specifier: "%.1f") kg")
                                .font(.headline)
                                .foregroundColor(.white)
                            Text("Weight")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        VStack {
                            Text("\(Double(d.height) / 10, specifier: "%.1f") m")
                                .font(.headline)
                                .foregroundColor(.white)
                            Text("Height")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(.vertical, 5)
                    
                    // Types & Favorites
                    HStack(spacing: 15) {
                        ForEach(d.types) { type in
                            Text(type.type.name.capitalized)
                                .font(.subheadline.bold())
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(Color.colorForType(type.type.name))
                                .foregroundColor(.white)
                                .cornerRadius(8)
                        }
                        
                        Button(action: {
                            favorites.toggleFavorite(pokemonRef.name)
                        }) {
                            Image(systemName: favorites.favoritePokemon.contains(pokemonRef.name) ? "heart.fill" : "heart")
                                .font(.title3)
                        }
                        .padding(10)
                        .background(Circle().fill(Color.white.opacity(0.15)))
                        .foregroundColor(.red)
                    }
                    .padding(.vertical, 10)
                    
                    // Statistics
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Statistics")
                            .font(.title2.bold())
                            .foregroundColor(.white)
                            .padding(.bottom, 4)
                        
                        ForEach(d.stats) { stat in
                            HStack {
                                Text(stat.stat.name.replacingOccurrences(of: "-", with: " ").capitalized)
                                    .font(.footnote)
                                    .foregroundColor(.gray)
                                    .frame(width: 120, alignment: .leading)
                                
                                ProgressView(value: Double(stat.baseStat), total: 255)
                                    .accentColor(.green)
                                    .scaleEffect(x: 1, y: 1.5, anchor: .center)
                                
                                Text("\(stat.baseStat)")
                                    .font(.footnote.bold())
                                    .foregroundColor(.white)
                                    .frame(width: 35, alignment: .trailing)
                            }
                        }
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 15).fill(Color.white.opacity(0.05)))
                    .padding(.horizontal)
                    
                }
                .padding(.bottom, 30)
                
            } else {
                ProgressView()
                    .scaleEffect(1.5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.top, 100)
                    .task { await fetchDetails() }
            }
        }
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color.colorForType(primaryType), Color.black.opacity(0.95)]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .ignoresSafeArea(edges: .bottom)
    }
    
    private func fetchDetails() async {
        if let url = URL(string: pokemonRef.url),
           let (data, _) = try? await URLSession.shared.data(from: url) {
            // Decodes safely onto main thread context
            if let decoded = try? JSONDecoder().decode(PokemonDetail.self, from: data) {
                await MainActor.run {
                    self.detail = decoded
                }
            }
        }
    }
}
