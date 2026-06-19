//
//  PokemonRowView.swift
//  Pokedy
//
//  Created by Saul Herrera on 6/14/26.
//

import SwiftUI

struct PokemonRowView: View {
    let pokemon: PokemonRef
    @State private var spriteURL: String?
    
    var body: some View {
        HStack(spacing: 16) {
            if let url = spriteURL {
                PokemonImage(url: url)
                    .frame(width: 50, height: 50)
                    .clipShape(Circle())
            } else {
                Circle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 50, height: 50)
            }
            
            VStack(alignment: .leading) {
                Text(pokemon.name.capitalized)
                    .font(.body)
                    .foregroundColor(.primary)
                
                Text(String(format: "#%03d", pokemon.pokeID))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
        .task {
            if spriteURL == nil {
                await fetchThumb()
            }
        }
    }
    
    private func fetchThumb() async {
        guard let url = URL(string: pokemon.url) else { return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let detail = try JSONDecoder().decode(PokemonDetail.self, from: data)
            self.spriteURL = detail.sprites.frontDefault
        } catch {
            print("Error cargando miniatura: \(error)")
        }
    }
}
