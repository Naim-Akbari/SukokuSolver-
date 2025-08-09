//
//  SudokuViewModel.swift
//  SudokuSolver
//
//  Created by Naim Akbary on 2025-08-09.
//

import SwiftUI
import Combine

final class SudokuViewModel: ObservableObject {
    @Published private(set) var board = SudokuBoard()
    @Published var selectedIndex: Int? = nil
    @Published var errorIndices: Set<Int> = []
    @Published var solverFilledIndices: Set<Int> = []
    @Published var isSolving: Bool = false
    @Published var showUnsolvableAlert: Bool = false

    // Save/load
    private let savesKey = "sudoku.saves.v1"
    private let saveSlots = 5

    // Step animation
    @Published var animateSteps: Bool = true
    @Published var stepDelay: Double = 0.04 // seconds

    private var solveTask: Task<Void, Never>? = nil

    init() {
        loadDefaultIfNeeded()
    }

    // MARK: - Input API
    func setValue(_ value: Int, at index: Int) {
        guard index >= 0 && index < 81 else { return }
        let row = index / 9
        let col = index % 9
        board[row, col] = value
        solverFilledIndices.remove(index)
        validateAll()
    }

    func clearCell(at index: Int) {
        guard index >= 0 && index < 81 else { return }
        let row = index / 9
        let col = index % 9
        board[row, col] = 0
        solverFilledIndices.remove(index)
        validateAll()
    }

    func clearAll() {
        board = SudokuBoard()
        selectedIndex = nil
        solverFilledIndices.removeAll()
        errorIndices.removeAll()
    }

    // MARK: - Validation
    func validateAll() {
        errorIndices.removeAll()
        for idx in 0..<81 {
            let val = board.cells[idx]
            if val == 0 { continue }
            let row = idx / 9
            let col = idx % 9
            // check duplicates in row
            for c in 0..<9 where c != col {
                if board[row, c] == val { errorIndices.insert(idx); break }
            }
            // check duplicates in col
            for r in 0..<9 where r != row {
                if board[r, col] == val { errorIndices.insert(idx); break }
            }
            // check block
            let br = (row / 3) * 3
            let bc = (col / 3) * 3
            for r in br..<(br+3) {
                for c in bc..<(bc+3) {
                    let otherIdx = r*9 + c
                    if otherIdx != idx && board[r, c] == val {
                        errorIndices.insert(idx)
                        break
                    }
                }
            }
        }
    }

    // MARK: - Solve
    func solve(fullSpeed: Bool = true) {
        validateAll()
        guard errorIndices.isEmpty else {
            withAnimation { showUnsolvableAlert = true }
            return
        }
        isSolving = true
        solverFilledIndices.removeAll()
        let current = board

        // Fast path (no step animation or fullSpeed requested)
        if fullSpeed || !animateSteps {
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                guard let self = self else { return }
                if let solved = SudokuSolver.solve(current) {
                    DispatchQueue.main.async {
                        self.board = solved
                        for i in 0..<81 where current.cells[i] == 0 && solved.cells[i] != 0 {
                            self.solverFilledIndices.insert(i)
                        }
                        withAnimation(.easeIn) { self.isSolving = false }
                    }
                } else {
                    DispatchQueue.main.async {
                        withAnimation { self.showUnsolvableAlert = true }
                        self.isSolving = false
                    }
                }
            }
            return
        }

        // Step-by-step solving using a Task (cancellable)
        solveTask?.cancel()
        solveTask = Task {
            // Run the solver synchronously but with a step handler that updates the UI.
            let solved = SudokuSolver.solve(current) { stepBoard, placedIndex in
                // update UI on main actor
                Task { @MainActor in
                    self.board = stepBoard
                    if let idx = placedIndex {
                        self.solverFilledIndices.insert(idx)
                    }
                }
                // brief pause so the user can see steps (blocks the solver thread)
                Thread.sleep(forTimeInterval: self.stepDelay)
            }

            if let solved = solved {
                await MainActor.run {
                    self.board = solved
                    for i in 0..<81 where current.cells[i] == 0 && solved.cells[i] != 0 {
                        self.solverFilledIndices.insert(i)
                    }
                    self.isSolving = false
                }
            } else {
                await MainActor.run {
                    self.showUnsolvableAlert = true
                    self.isSolving = false
                }
            }
        }
    }

    func cancelSolving() {
        solveTask?.cancel()
        isSolving = false
    }

    // MARK: - Save / Load
    func save(slot: Int) {
        guard slot >= 0 && slot < saveSlots else { return }
        var saves = loadAllSaves()
        if saves.count != saveSlots { saves = Array(repeating: SudokuBoard(), count: saveSlots) }
        saves[slot] = board
        if let data = try? JSONEncoder().encode(saves.map { $0.cells }) {
            UserDefaults.standard.set(data, forKey: savesKey)
        }
    }

    func load(slot: Int) {
        guard slot >= 0 && slot < saveSlots else { return }
        let saves = loadAllSaves()
        if saves.count == saveSlots {
            board = saves[slot]
            validateAll()
        }
    }

    func loadAllSaves() -> [SudokuBoard] {
        guard let data = UserDefaults.standard.data(forKey: savesKey),
              let raw = try? JSONDecoder().decode([[Int]].self, from: data) else { return Array(repeating: SudokuBoard(), count: saveSlots) }
        return raw.map { SudokuBoard(cells: $0) }
    }

    private func loadDefaultIfNeeded() {
        let saves = loadAllSaves()
        if saves.allSatisfy({ $0.isEmpty }) {
            // leave empty default
        }
    }
}
