import SwiftUI

struct SudokuGameView: View {
    @EnvironmentObject var scoreManager: ScoreManager
    @Environment(\.dismiss) var dismiss
    
    @State private var lives = 3
    @State private var selectedCell: (row: Int, col: Int)? = nil
    @State private var gameOver = false
    @State private var gameWon = false
    @State private var isLoading = false
    
    @State private var board: [[Int]] = []
    @State private var solution: [[Int]] = []
    @State private var difficulty: String = "Loading..."
    
    @State private var animatingCells: Set<[Int]> = []
    
    let optionColumns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)
    
    var currentSelectedPokemonID: Int {
        guard let cell = selectedCell else { return 0 }
        return board[cell.row][cell.col]
    }
    
    var body: some View {
        VStack(spacing: 7) {
            HStack {
                Text("Lives: ")
                        .font(.headline)
                ForEach(0..<max(0, lives), id: \.self) { _ in
                        PokemonImage(url: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/132.png")
                            .frame(width: 42, height: 42)
                    }
                Spacer()
                Text("Difficulty: \(difficulty.capitalized)")
                    .font(.caption)
                    .bold()
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.purple.opacity(0.1))
                    .foregroundColor(.purple)
                    .cornerRadius(8)
            }
            .font(.headline)
            .padding(.horizontal)

            // SUDOKU GRID BOARD
            if isLoading {
                VStack(spacing: 20) {
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("Connecting...")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(height: 360)
            } else if !board.isEmpty {
                VStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { blockRow in
                        HStack(spacing: 4) {
                            ForEach(0..<3, id: \.self) { blockCol in
                                
                                VStack(spacing: 1) {
                                    ForEach(0..<3, id: \.self) { innerRow in
                                        HStack(spacing: 1) {
                                            ForEach(0..<3, id: \.self) { innerCol in
                                                
                                                // Map to Global 9x9 Coordinates
                                                let globalRow = blockRow * 3 + innerRow
                                                let globalCol = blockCol * 3 + innerCol
                                                let cellValue = board[globalRow][globalCol]
                                                let cellCoord = [globalRow, globalCol]
                                                
                                                Button(action: {
                                                    selectedCell = (globalRow, globalCol)
                                                }) {
                                                    ZStack {
                                                        Rectangle()
                                                            .fill(getCellBackgroundColor(row: globalRow, col: globalCol, value: cellValue))
                                                            .frame(width: 38, height: 38)
                                                        
                                                        if cellValue != 0 {
                                                            PokemonImage(url: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/\(cellValue).png")
                                                                .frame(width: 32, height: 32)
                                                        }
                                                    }
                                                }
                                                .border(Color.gray.opacity(0.15))
                                                .scaleEffect(animatingCells.contains(cellCoord) ? 1.25 : 1.0)
                                                .animation(.spring(response: 0.3, dampingFraction: 0.5), value: animatingCells.contains(cellCoord))
                                            }
                                        }
                                    }
                                }
                                .padding(2)
                                .border(getSectionBorderColor(row: blockRow, col: blockCol), width: 3)
                                .background(Color.gray.opacity(0.1))
                            }
                        }
                    }
                }
                .background(Color.black.opacity(0.15))
                .padding(.horizontal)
            }

            Text("Select a cell and tap its matching Pokémon below:")
                .font(.caption)
                .foregroundColor(.secondary)

            // FIXED 3X3 OPTIONS GRID
            LazyVGrid(columns: optionColumns, spacing: 10) {
                ForEach(1...9, id: \.self) { num in
                    Button(action: { playNumber(num) }) {
                        HStack {
                            PokemonImage(url: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/\(num).png")
                                .frame(width: 35, height: 35)
                            Text("#\(num)")
                                .font(.footnote)
                                .bold()
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(currentSelectedPokemonID == num ? Color.orange.opacity(0.3) : Color.gray.opacity(0.1))
                        .foregroundColor(.primary)
                        .cornerRadius(10)
                    }
                    .disabled(selectedCell == nil || isLoading)
                }
            }
            .padding(.horizontal)
            
            
            // NEW GAME BUTTON
            Button(action: { Task { await fetchNewSudoku() } }) {
                HStack {
                    Text("New Game")
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.purple)
                .cornerRadius(12)
                .padding(.horizontal)
            }
            .disabled(isLoading)
        }
        .navigationTitle("Pokédoku")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if board.isEmpty { await fetchNewSudoku() }
        }
        // Alerts
        .alert("Game Over", isPresented: $gameOver) {
            Button("Play Again") { Task { await fetchNewSudoku() } }
            Button("Exit") { dismiss() }
        } message: {
            Text(gameWon ? "Congratulations! You solved the Sudoku. +100 points." : "You ran out of lives.")
        }
    }
    
    // MARK: - CORE GAMEPLAY LOGIC
    
    private func playNumber(_ num: Int) {
        guard let cell = selectedCell else { return }
        // Block editing if the number is already correctly locked into the solution
        guard board[cell.row][cell.col] != solution[cell.row][cell.col] else { return }
        
        if solution[cell.row][cell.col] == num {
            board[cell.row][cell.col] = num
            // Trigger animation evaluation
            checkLineOrBoxCompletions(row: cell.row, col: cell.col)
            checkWinCondition()
        } else {
            lives -= 1
            if lives <= 0 { gameOver = true }
        }
    }
    
    private func checkWinCondition() {
        if board == solution {
            scoreManager.addPoints(100)
            gameWon = true
            gameOver = true
        }
    }
    

    private func getSectionBorderColor(row: Int, col: Int) -> Color {
        let index = row * 3 + col
        let colors: [Color] = [.blue, .green, .orange]
        return colors[index % colors.count]
    }
    
    private func getCellBackgroundColor(row: Int, col: Int, value: Int) -> Color {
        let coord = [row, col]
        
        if animatingCells.contains(coord) {
            return Color.green.opacity(0.7)
        } else if selectedCell?.row == row && selectedCell?.col == col {
            return Color.blue.opacity(0.3) // Selection
        } else if currentSelectedPokemonID > 0 && value == currentSelectedPokemonID {
            return Color.yellow.opacity(0.4)
        } else {
            return Color.white
        }
    }
    
    private func checkLineOrBoxCompletions(row: Int, col: Int) {
        var cellsToAnimate: [[Int]] = []
        
        let isRowComplete = (0..<9).allSatisfy { board[row][$0] != 0 }
        if isRowComplete {
            for c in 0..<9 { cellsToAnimate.append([row, c]) }
        }
        
        let isColComplete = (0..<9).allSatisfy { board[$0][col] != 0 }
        if isColComplete {
            for r in 0..<9 { cellsToAnimate.append([r, col]) }
        }
        let boxStartRow = (row / 3) * 3
        let boxStartCol = (col / 3) * 3
        var isBoxComplete = true
        
        for r in boxStartRow..<boxStartRow+3 {
            for c in boxStartCol..<boxStartCol+3 {
                if board[r][c] == 0 { isBoxComplete = false }
            }
        }
        
        if isBoxComplete {
            for r in boxStartRow..<boxStartRow+3 {
                for c in boxStartCol..<boxStartCol+3 {
                    cellsToAnimate.append([r, c])
                }
            }
        }
        
        if !cellsToAnimate.isEmpty {
            withAnimation(.easeInOut(duration: 0.4)) {
                for cell in cellsToAnimate {
                    animatingCells.insert(cell)
                }
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    for cell in cellsToAnimate {
                        animatingCells.remove(cell)
                    }
                }
            }
        }
    }
    
    // MARK: - API NETWORKING
    @MainActor
    private func fetchNewSudoku() async {
        isLoading = true
        selectedCell = nil
        lives = 3
        gameWon = false
        gameOver = false
        animatingCells.removeAll()
        
        guard let url = URL(string: "https://sudoku-api.vercel.app/api/dosuku") else {
            isLoading = false
            return
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decodedResponse = try JSONDecoder().decode(SudokuAPIResponse.self, from: data)
            
            if let firstGrid = decodedResponse.newboard.grids.first {
                self.board = firstGrid.value
                self.solution = firstGrid.solution
                self.difficulty = firstGrid.difficulty
            }
        } catch {
            print("Error parsing Sudoku API: \(error)")
        }
        
        isLoading = false
    }
}
