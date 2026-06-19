//
//  SudokuResponse.swift
//  Pokedy
//
//  Created by Saul Herrera on 6/18/26.
//

import Foundation

struct SudokuAPIResponse: Codable {
    let newboard: SudokuBoardContainer
}

struct SudokuBoardContainer: Codable {
    let grids: [SudokuGrid]
}

struct SudokuGrid: Codable {
    let value: [[Int]]
    let solution: [[Int]]
    let difficulty: String
}
