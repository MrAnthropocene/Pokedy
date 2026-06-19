//
//  PokemonColors.swift
//  Pokedy
//
//  Created by Saul Herrera on 6/15/26.
//

import SwiftUI

extension Color {
    static func colorForType(_ type: String) -> Color {
        switch type {
        case "normal": return Color(hex: "A8A878")
        case "fire": return Color(hex: "F08030")
        case "water": return Color(hex: "6890F0")
        case "electric": return Color(hex: "F8D030")
        case "grass": return Color(hex: "78C850")
        case "ice": return Color(hex: "98D8D8")
        case "fighting": return Color(hex: "C03028")
        case "poison": return Color(hex: "A040A0")
        case "ground": return Color(hex: "E0C068")
        case "flying": return Color(hex: "A890F0")
        case "psychic": return Color(hex: "F85888")
        case "bug": return Color(hex: "A8B820")
        case "rock": return Color(hex: "B8A038")
        case "ghost": return Color(hex: "705898")
        case "dragon": return Color(hex: "7038F8")
        case "steel": return Color(hex: "B8B8D0")
        case "fairy": return Color(hex: "EE99AC")
        case "dark": return Color(hex: "705848")
        default: return Color.gray
        }
    }
}

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgbValue: UInt64 = 0
        scanner.scanHexInt64(&rgbValue)
        self.init(red: Double((rgbValue & 0xFF0000) >> 16) / 255.0,
                  green: Double((rgbValue & 0x00FF00) >> 8) / 255.0,
                  blue: Double(rgbValue & 0x0000FF) / 255.0)
    }
}
