//
//  Extensions.swift
//  SudokuSolver
//
//  Created by Naim Akbary on 2025-08-09.
//

import SwiftUI

// MARK: - View Modifiers
extension View {
    /// Apply a shake animation for error feedback
    func shakeEffect(trigger: Bool) -> some View {
        self.modifier(Shake(animatableData: trigger ? 1 : 0))
    }
}

// MARK: - Shake Animation Modifier
struct Shake: GeometryEffect {
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(
            CGAffineTransform(translationX: 10 * sin(animatableData * .pi * 3), y: 0)
        )
    }
}

// MARK: - Color Helpers
extension Color {
    static let sudokuBackground = Color(red: 249/255, green: 250/255, blue: 251/255) // #F9FAFB
    static let sudokuPrimary = Color(red: 59/255, green: 130/255, blue: 246/255) // #3B82F6
    static let sudokuSecondary = Color(red: 249/255, green: 115/255, blue: 22/255) // #F97316
}
