//
//  SudokuSolver.swift
//  SudokuSolver
//
//  Created by Naim Akbary on 2025-08-09.
//
import Foundation

/// Backtracking Sudoku solver with optional step-by-step callback.
final class SudokuSolver {
    typealias StepHandler = (_ board: SudokuBoard, _ placedIndex: Int?) -> Void

    /// Solve a board. Returns solved board or nil if unsolvable.
    /// If stepHandler is provided, it's called each time a value is placed (or removed with placedIndex == nil when backtracking).
    static func solve(_ board: SudokuBoard, stepHandler: StepHandler? = nil) -> SudokuBoard? {
        var board = board
        let emptyIndex = board.cells.firstIndex(of: 0)
        guard let _ = emptyIndex else { return board } // already solved

        func isValid(_ board: SudokuBoard, at idx: Int, value: Int) -> Bool {
            let row = idx / 9
            let col = idx % 9
            // row
            for c in 0..<9 { if board[row, c] == value { return false } }
            // col
            for r in 0..<9 { if board[r, col] == value { return false } }
            // block
            let br = (row / 3) * 3
            let bc = (col / 3) * 3
            for r in br..<(br+3) {
                for c in bc..<(bc+3) {
                    if board[r, c] == value { return false }
                }
            }
            return true
        }

        func findEmpty() -> Int? {
            return board.cells.firstIndex(of: 0)
        }

        var found = false
        func backtrack() -> Bool {
            guard let idx = findEmpty() else { return true }
            let row = idx / 9
            let col = idx % 9

            for num in 1...9 {
                if isValid(board, at: idx, value: num) {
                    board[row, col] = num
                    stepHandler?(board, idx)
                    if backtrack() { return true }
                    // backtrack
                    board[row, col] = 0
                    stepHandler?(board, nil)
                }
            }
            return false
        }

        if backtrack() { return board }
        return nil
    }
}
