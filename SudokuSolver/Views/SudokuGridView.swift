//
//  SudokuGridView.swift
//  SudokuSolver
//
//  Created by Naim Akbary on 2025-08-09.
//

import SwiftUI

struct SudokuGridView: View {
    @ObservedObject var viewModel: SudokuViewModel
    
    private let cellSize: CGFloat = 42
    private let subgridSpacing: CGFloat = 4
    private let cellSpacing: CGFloat = 1

    var body: some View {
        VStack(spacing: subgridSpacing) {
            ForEach(0..<3, id: \.self) { blockRow in
                HStack(spacing: subgridSpacing) {
                    ForEach(0..<3, id: \.self) { blockCol in
                        subgridView(blockRow: blockRow, blockCol: blockCol)
                    }
                }
            }
        }
        .padding(8)
        .background(Color(.systemGray3))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        .animation(.easeInOut(duration: 0.2), value: viewModel.selectedIndex)
    }
    
    private func subgridView(blockRow: Int, blockCol: Int) -> some View {
        VStack(spacing: cellSpacing) {
            ForEach(0..<3, id: \.self) { row in
                HStack(spacing: cellSpacing) {
                    ForEach(0..<3, id: \.self) { col in
                        let globalRow = blockRow * 3 + row
                        let globalCol = blockCol * 3 + col
                        let index = globalRow * 9 + globalCol
                        
                        SudokuCellView(
                            value: viewModel.board.cells[index],
                            isEditable: true,
                            isSelected: viewModel.selectedIndex == index,
                            isHighlighted: isHighlighted(row: globalRow, col: globalCol),
                            isError: viewModel.errorIndices.contains(index),
                            isSolverFilled: viewModel.solverFilledIndices.contains(index),
                            onSelect: {
                                withAnimation(.easeInOut(duration: 0.15)) {
                                    viewModel.selectedIndex = index
                                }
                            }
                        )
                        .frame(width: cellSize, height: cellSize)
                    }
                }
            }
        }
        .background(Color(.systemBackground))
        .cornerRadius(6)
    }
    
    private func isHighlighted(row: Int, col: Int) -> Bool {
        guard let selectedIndex = viewModel.selectedIndex else { return false }
        
        let selectedRow = selectedIndex / 9
        let selectedCol = selectedIndex % 9
        
        // Highlight if in same row, column, or 3x3 block
        let sameRow = row == selectedRow
        let sameCol = col == selectedCol
        let sameBlock = (row / 3 == selectedRow / 3) && (col / 3 == selectedCol / 3)
        
        return sameRow || sameCol || sameBlock
    }
}
