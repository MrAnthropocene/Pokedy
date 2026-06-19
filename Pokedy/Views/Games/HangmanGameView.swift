//
//  HangmanGameView.swift
//  Pokedy
//
//  Created by Saul Herrera on 6/18/26.
//

import SwiftUI

struct HangmanGameView: View {
    @EnvironmentObject var scoreManager: ScoreManager
    @Environment(\.dismiss) var dismiss
    
    let pokemonDatabase = [
        ("PIKACHU", 25), ("CHARIZARD", 6), ("BULBASAUR", 1),
        ("SQUIRTLE", 7), ("MEWTWO", 150), ("SNORLAX", 143),
        ("GENGAR", 94), ("JIGGLYPUFF", 39), ("EEVEE", 133)
    ]
    
    @State private var currentPokemon: (name: String, id: Int) = ("", 0)
    @State private var guessedLetters: Set<Character> = []
    @State private var mistakes = 0
    @State private var gameWon = false
    @State private var gameOver = false
    
    let allowedMistakes = 6
    let alphabet = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ")
    
    var body: some View {
        VStack(spacing: 25) {
            Text("Intentos restantes: \(allowedMistakes - mistakes)")
                .font(.headline)
                .foregroundColor(mistakes >= 3 ? .red : .primary)
            
            Spacer()
            
            if gameWon {
                VStack {
                    PokemonImage(url: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/\(currentPokemon.id).png")
                        .frame(width: 150, height: 150)
                    Text("¡Es \(currentPokemon.name)!").font(.title).bold().foregroundColor(.green)
                }
            } else {
                HStack(spacing: 12) {
                    ForEach(Array(currentPokemon.name), id: \.self) { letter in
                        Text(guessedLetters.contains(letter) ? String(letter) : "_")
                            .font(.system(size: 28, weight: .bold, design: .monospaced))
                    }
                }
            }
            
            Spacer()
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 6), spacing: 8) {
                ForEach(alphabet, id: \.self) { letter in
                    Button(String(letter)) {
                        guessLetter(letter)
                    }
                    .padding(10)
                    .background(guessedLetters.contains(letter) ? Color.gray.opacity(0.3) : Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                    .disabled(guessedLetters.contains(letter) || gameOver || gameWon)
                }
            }
            .padding()
        }
        .navigationTitle("Who is it?")
        .onAppear { startNewGame() }
        .alert(gameWon ? "¡Ganaste!" : "Lost!", isPresented: $gameOver) {
            Button("Next Pokémon") { startNewGame() }
            Button("Exit") { dismiss() }
        } message: {
            Text(gameWon ? "Earned 50 points!" : "Pokémon was \(currentPokemon.name).")
        }
    }
    
    private func startNewGame() {
        currentPokemon = pokemonDatabase.randomElement()!
        guessedLetters = []
        mistakes = 0
        gameWon = false
        gameOver = false
    }
    
    private func guessLetter(_ letter: Character) {
        guessedLetters.insert(letter)
        
        if !currentPokemon.name.contains(letter) {
            mistakes += 1
            if mistakes >= allowedMistakes {
                gameOver = true
            }
        } else {
            let wordSet = Set(currentPokemon.name)
            if wordSet.isSubset(of: guessedLetters) {
                gameWon = true
                scoreManager.addPoints(50)
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    gameOver = true
                }
            }
        }
    }
}
