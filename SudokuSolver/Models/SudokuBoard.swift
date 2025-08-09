//
//  SudokuBoard.swift
//  SudokuSolver
//
//  Created by Naim Akbary on 2025-08-09.
//

import Foundation

/// Represents a 9x9 Sudoku board. Cells are integers 0..9 where 0 is empty.
struct SudokuBoard: Codable, Equatable {
    private(set) var cells: [Int] // 81 elements row-major

    init(cells: [Int]? = nil) {
        if let cells = cells, cells.count == 81 {
            self.cells = cells
        } else {
            self.cells = Array(repeating: 0, count: 81)
        }
    }

    /// Row/column subscript (mutating setter so the struct can be changed)
    subscript(row: Int, col: Int) -> Int {
        get { cells[row * 9 + col] }
        mutating set { cells[row * 9 + col] = newValue }
    }

    /// Convenience index-based subscript (0..80)
    subscript(index: Int) -> Int {
        get { cells[index] }
        mutating set { cells[index] = newValue }
    }

    func index(row: Int, col: Int) -> Int { row * 9 + col }

    func rowValues(_ row: Int) -> [Int] {
        (0..<9).map { self[row, $0] }
    }

    func colValues(_ col: Int) -> [Int] {
        (0..<9).map { self[$0, col] }
    }

    func blockValuesAt(row: Int, col: Int) -> [Int] {
        let br = (row / 3) * 3
        let bc = (col / 3) * 3
        var values = [Int]()
        for r in br..<(br+3) {
            for c in bc..<(bc+3) {
                values.append(self[r, c])
            }
        }
        return values
    }

    var isEmpty: Bool { cells.allSatisfy { $0 == 0 } }
}
