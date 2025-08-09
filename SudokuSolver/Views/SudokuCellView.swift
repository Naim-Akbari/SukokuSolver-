//
//  SudokuCellView.swift
//  SudokuSolver
//
//  Created by Naim Akbary on 2025-08-09.
//

import SwiftUI

struct SudokuCellView: View {
    let value: Int
    let isEditable: Bool
    let isSelected: Bool
    let isHighlighted: Bool
    let isError: Bool
    let isSolverFilled: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: { onSelect() }) {
            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(cellBackground)
                
                Text(value == 0 ? "" : "\(value)")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(textColor)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .strokeBorder(cellBorder, lineWidth: borderWidth)
            )
        }
        .buttonStyle(.plain)
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .shadow(color: isSelected ? .blue.opacity(0.2) : .clear, radius: 2, x: 0, y: 1)
        .animation(.easeInOut(duration: 0.1), value: isSelected)
    }

    private var cellBackground: Color {
        if isError {
            return Color(.systemRed).opacity(0.15)
        } else if isSelected {
            return .blue.opacity(0.2)
        } else if isHighlighted {
            return Color(.systemGray6)
        } else if isSolverFilled {
            return Color(.systemGreen).opacity(0.1)
        } else {
            return Color(.systemBackground)
        }
    }
    
    private var textColor: Color {
        if isError {
            return Color(.systemRed)
        } else if isSolverFilled {
            return Color(.systemGreen)
        } else {
            return Color(.label)
        }
    }

    private var cellBorder: Color {
        if isError {
            return Color(.systemRed).opacity(0.5)
        } else if isSelected {
            return .blue
        } else {
            return Color(.systemGray4)
        }
    }
    
    private var borderWidth: CGFloat {
        isSelected ? 2 : 0.5
    }
}
