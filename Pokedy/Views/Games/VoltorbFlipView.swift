//
//  VoltorbFlipView.swift
//  Pokedy
//
//  Created by Saul Herrera on 6/18/26.
//

import SwiftUI

struct VoltorbFlipView: View {
    @EnvironmentObject var scoreManager: ScoreManager
    @StateObject private var gameManager = VoltorbFlipManager()
    

    let cardColumns = Array(repeating: GridItem(.fixed(50), spacing: 12), count: 5)
    var body: some View {
        VStack(spacing: 12) {
            // MARK: - ENCABEZADO ESTILO RETRO (DS)
            VStack(spacing: 4) {
                Text("VOLTORB FLIP Lv. \(gameManager.currentLevel)")
                    .font(.title2.bold())
                    .foregroundColor(.primary)
                Text("Flip Cards and Collect Coins!")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.top)
            
            HStack(spacing: 15) {
                VStack {
                    Text("Collected in Game")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(gameManager.coinsInCurrentGame)")
                        .font(.title3.bold())
                        .frame(width: 120, height: 35)
                        .background(Color(.systemGray5))
                        .cornerRadius(6)
                }
                
                VStack {
                    Text("Total Balance")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(scoreManager.score) pts")
                        .font(.title3.bold())
                        .foregroundColor(.yellow)
                        .frame(width: 120, height: 35)
                        .background(Color(.systemGray5))
                        .cornerRadius(6)
                }
            }
            

            HStack(alignment: .center, spacing: 12) {
                VStack(spacing: 12) {
                    
                    LazyVGrid(columns: cardColumns, spacing: 12) {
                        ForEach(0..<25, id: \.self) { index in
                            CardView(card: gameManager.board[index])
                                .onTapGesture {
                                    withAnimation(.spring()) {
                                        gameManager.flipCard(at: index, scoreManager: scoreManager)
                                    }
                                }
                        }
                    }
                    
                    HStack(spacing: 12) {
                        ForEach(0..<5, id: \.self) { col in
                            RowColInfoView(sum: gameManager.colSums[col], voltorbs: gameManager.colVoltorbs[col])
                        }
                    }
                }
                
                VStack(spacing: 12) {
                    ForEach(0..<5, id: \.self) { row in
                        RowColInfoView(sum: gameManager.rowSums[row], voltorbs: gameManager.rowVoltorbs[row])
                    }
                    
                    VStack {
                        Image("voltorb")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 24, height: 24)
                    }
                    .frame(width: 50, height: 55)
                    .background(Color(.systemGray4))
                    .cornerRadius(6)
                }
            }
            .padding(14)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(14)
            .padding(.horizontal, 10)
            
            if gameManager.isGameOver {
                VStack {
                    Text("💥 GAME OVER! O pts").font(.headline).foregroundColor(.red)
                    Button("Play Again") { gameManager.startLevel(gameManager.currentLevel) }
                        .buttonStyle(.borderedProminent).tint(.red)
                }
            } else if gameManager.hasWon {
                VStack {
                    Text("🎉 Level completed!").font(.headline).foregroundColor(.green)
                    Button("Advance to Lv. \(gameManager.currentLevel + 1)") {
                        gameManager.startLevel(gameManager.currentLevel + 1)
                    }
                    .buttonStyle(.borderedProminent).tint(.green)
                }
            } else {
                Text("Memo Mode: Long press card to flag Voltorbs.")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
    }
}

struct CardView: View {
    let card: VoltorbCard
    
    var body: some View {
        ZStack {
            if card.isFlipped {
                RoundedRectangle(cornerRadius: 6)
                    .fill(card.value == 0 ? Color(.systemGray5) : Color(.systemBackground))
                
                if card.value == 0 {
                    Image("voltorb")
                        .resizable()
                        .scaledToFit()
                        .padding(8)
                } else {
                    Text("\(card.value)")
                        .font(.title2.bold())
                        .foregroundColor(.primary)
                }
            } else {
                Image("flipcard")
                    .resizable()
                    .scaledToFill()
            }
        }
        .frame(width: 50, height: 55)
        .cornerRadius(6)
    }
}
struct RowColInfoView: View {
    let sum: Int
    let voltorbs: Int
    
    var body: some View {
        VStack(spacing: 2) {
            Text(String(format: "%02d", sum))
                .font(.system(.footnote, design: .monospaced).bold())
                .foregroundColor(.primary)
            
            Divider().background(Color.primary.opacity(0.2))

            HStack(spacing: 2) {
                Image("voltorb")
                    .resizable()
                    .frame(width: 10, height: 10)
                Text("\(voltorbs)")
                    .font(.caption2.bold())
                    .foregroundColor(.red)
            }
        }
        .frame(width: 50, height: 55)
        .background(Color(.systemBackground))
        .cornerRadius(6)
        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.gray.opacity(0.3), lineWidth: 1))
    }
}

extension Color {
    static let emeraldGreen = Color(red: 46/255, green: 139/255, blue: 87/255)
}
