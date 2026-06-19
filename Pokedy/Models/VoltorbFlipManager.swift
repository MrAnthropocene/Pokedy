import Foundation
internal import Combine

struct VoltorbCard: Identifiable {
    let id = UUID()
    let value: Int // 0: Voltorb, 1, 2, 3
    var isFlipped: Bool = false
    var isMemoVoltorb: Bool = false
}

class VoltorbFlipManager: ObservableObject {
    @Published var board: [VoltorbCard] = []
    @Published var currentLevel = 1
    @Published var isGameOver = false
    @Published var hasWon = false
    @Published var coinsInCurrentGame = 0
    
    // hints
    @Published var rowSums: [Int] = Array(repeating: 0, count: 5)
    @Published var rowVoltorbs: [Int] = Array(repeating: 0, count: 5)
    @Published var colSums: [Int] = Array(repeating: 0, count: 5)
    @Published var colVoltorbs: [Int] = Array(repeating: 0, count: 5)
    

    private let levelConfig: [Int: (voltorbs: Int, x2: Int, x3: Int)] = [
        1: (voltorbs: 6, x2: 3, x3: 2),
        2: (voltorbs: 7, x2: 4, x3: 2),
        3: (voltorbs: 8, x2: 4, x3: 3),
        4: (voltorbs: 8, x2: 5, x3: 3),
        5: (voltorbs: 9, x2: 5, x3: 4),
        6: (voltorbs: 9, x2: 6, x3: 4),
        7: (voltorbs: 10, x2: 6, x3: 5),
        8: (voltorbs: 10, x2: 7, x3: 5)
    ]
    
    init() {
        startLevel(1)
    }
    
    func startLevel(_ level: Int) {
        currentLevel = max(1, min(level, 8))
        isGameOver = false
        hasWon = false
        coinsInCurrentGame = 0
        
        let config = levelConfig[currentLevel] ?? (voltorbs: 6, x2: 3, x3: 2)
        
        var pool: [Int] = []
        pool += Array(repeating: 0, count: config.voltorbs)
        pool += Array(repeating: 2, count: config.x2)
        pool += Array(repeating: 3, count: config.x3)
        
        while pool.count < 25 {
            pool.append(1)
        }
        
        pool.shuffle()
        board = pool.map { VoltorbCard(value: $0) }
        
        calculateHints()
    }
    
    private func calculateHints() {
        rowSums = Array(repeating: 0, count: 5)
        rowVoltorbs = Array(repeating: 0, count: 5)
        colSums = Array(repeating: 0, count: 5)
        colVoltorbs = Array(repeating: 0, count: 5)
        
        for row in 0..<5 {
            for col in 0..<5 {
                let card = board[row * 5 + col]
                rowSums[row] += card.value
                if card.value == 0 { rowVoltorbs[row] += 1 }
                
                colSums[col] += card.value
                if card.value == 0 { colVoltorbs[col] += 1 }
            }
        }
    }
    
    func flipCard(at index: Int, scoreManager: ScoreManager) {
        guard !isGameOver && !hasWon && !board[index].isFlipped else { return }
        
        board[index].isFlipped = true
        let value = board[index].value
        
        if value == 0 {
            isGameOver = true
            coinsInCurrentGame = 0

            currentLevel = max(1, currentLevel - 1)
        } else {
            if coinsInCurrentGame == 0 {
                coinsInCurrentGame = value
            } else {
                coinsInCurrentGame *= value
            }
            
            checkWinCondition(scoreManager: scoreManager)
        }
    }
    
    private func checkWinCondition(scoreManager: ScoreManager) {

        let win = !board.contains { !$0.isFlipped && $0.value > 1 }
        
        if win {
            hasWon = true
            scoreManager.score += coinsInCurrentGame
        }
    }
}
