//
//  ContentView.swift
//  SudokuSolver
//
//  Created by Naim Akbary on 2025-08-09.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = SudokuViewModel()
    @State private var selectedNumber: Int? = nil
    
    var body: some View {
        VStack(spacing: 24) {
            header
            SudokuGridView(viewModel: viewModel)
            numberPadSection
            actionButtons
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color(.systemBackground))
        .animation(.easeInOut(duration: 0.2), value: selectedNumber)
    }

    // MARK: - Header
    private var header: some View {
        HStack {
            Image(systemName: "grid.circle.fill")
                .font(.title2)
                .foregroundColor(.blue)
            Text("Sudoku Solver")
                .font(.title)
                .fontWeight(.bold)
                .fontDesign(.rounded)
            Spacer()
        }
    }

    // MARK: - Number Pad Section
    private var numberPadSection: some View {
        VStack(spacing: 16) {
            numberPad
            clearButton
        }
    }
    
    // MARK: - Number Pad (3x3 Grid)
    private var numberPad: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
            ForEach(1...9, id: \.self) { number in
                numberButton(for: number)
            }
        }
        .padding(.horizontal, 20)
    }
    
    private func numberButton(for number: Int) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                selectedNumber = number
                if let selectedIndex = viewModel.selectedIndex {
                    viewModel.setValue(number, at: selectedIndex)
                }
            }
        } label: {
            Text("\(number)")
                .font(.title2)
                .fontWeight(.semibold)
                .fontDesign(.rounded)
                .frame(width: 50, height: 50)
                .foregroundColor(selectedNumber == number ? .white : Color(.label))
                .background(
                    Circle()
                        .fill(selectedNumber == number ? .blue : Color(.systemGray5))
                        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                )
        }
        .scaleEffect(selectedNumber == number ? 1.05 : 1.0)
    }
    
    // MARK: - Clear Button
    private var clearButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                if let selectedIndex = viewModel.selectedIndex {
                    viewModel.clearCell(at: selectedIndex)
                }
                selectedNumber = nil
            }
        } label: {
            Text("Clear")
                .font(.headline)
                .fontWeight(.medium)
                .fontDesign(.rounded)
                .foregroundColor(Color(.label))
                .frame(maxWidth: 120)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(
                    Capsule()
                        .fill(Color(.systemGray6))
                        .shadow(color: .black.opacity(0.05), radius: 1, x: 0, y: 1)
                )
        }
        .disabled(viewModel.selectedIndex == nil)
        .opacity(viewModel.selectedIndex == nil ? 0.6 : 1.0)
    }

    // MARK: - Action Buttons
    private var actionButtons: some View {
        HStack(spacing: 16) {
            Button {
                withAnimation(.easeInOut) {
                    viewModel.solve()
                }
            } label: {
                Text("Solve")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .fontDesign(.rounded)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundColor(.white)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.blue)
                            .shadow(color: .blue.opacity(0.3), radius: 4, x: 0, y: 2)
                    )
            }
            .disabled(viewModel.isSolving)
            
            Button {
                withAnimation(.easeInOut) {
                    viewModel.clearAll()
                    selectedNumber = nil
                }
            } label: {
                Text("Clear All")
                    .font(.headline)
                    .fontWeight(.medium)
                    .fontDesign(.rounded)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundColor(Color(.label))
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray5))
                            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                    )
            }
        }
    }
}

#Preview {
    ContentView()
        .accentColor(.blue)
}
