//
//  GamesHubView.swift
//  Pokedy
//
//  Created by Saul Herrera on 6/16/26.
//

import SwiftUI

struct GamesHubView: View {
    @EnvironmentObject var scoreManager: ScoreManager
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                // Tarjeta de Puntuación
                VStack {
                    Text("PTS")
                        .font(.caption)
                        .bold()
                        .foregroundColor(.secondary)
                    Text("\(scoreManager.score)")
                        .font(.system(size: 48, weight: .black, design: .rounded))
                        .foregroundColor(.blue)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 15).fill(Color.gray.opacity(0.1)))
                .padding(.horizontal)

                // Lista de Juegos
                ScrollView {
                    VStack(spacing: 20) {
                        NavigationLink(destination: SudokuGameView().environmentObject(scoreManager)) {
                            GameMenuRow(title: "Pokédoku", description: "Complete the board using the first 9 Pokémon.", icon: "grid.equalToSuperview", points: 100, color: .purple)
                        }
                        
                        NavigationLink(destination: VoltorbFlipView().environmentObject(scoreManager)) {
                            GameMenuRow(title: "Voltorb Flip", description: "Try to not cath the voltorb!", icon: "textformat.abc.dottedtextbox", points: 50, color: .orange)
                        }
                        

                        GameMenuRow(title: "Coming soon...", description: "¡New Game!", icon: "lock.fill", points: 0, color: .gray)
                            .opacity(0.6)
                    }
                    .padding()
                }
            }
            .navigationTitle("PokéGames")
        }
    }
}

struct GameMenuRow: View {
    let title: String
    let description: String
    let icon: String
    let points: Int
    let color: Color
    
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(.white)
                .frame(width: 60, height: 60)
                .background(Circle().fill(color))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)
                if points > 0 {
                    Text("+\(points) pts")
                        .font(.caption2).bold()
                        .foregroundColor(color)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 15).fill(Color.gray.opacity(0.05)))
    }
}

