//
//  Pokemon.swift
//  Pokedy
//
//  Created by Saul Herrera on 6/15/26.
//

import Foundation

struct PokemonResponse: Codable {
    let next: String?
    let results: [PokemonRef]
}

struct PokemonRef: Codable, Identifiable {
    var id: String { name }
    let name: String
    let url: String
    

    var pokeID: Int {
        if let idString = url.split(separator: "/").last,
           let idNumber = Int(idString) {
            return idNumber
        }
        return 0
    }
    

    init(id: Int, name: String = "Unknown Pokémon") {
        self.name = name
        self.url = "https://pokeapi.co/api/v2/pokemon/\(id)/"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.url = try container.decode(String.self, forKey: .url)
    }
}

struct PokemonDetail: Codable {
    let id: Int
    let height: Int
    let weight: Int
    let sprites: Sprites
    let types: [TypeEntry]
    let stats: [StatEntry]
}

struct Sprites: Codable {
    let frontDefault: String?
    let frontShiny: String?

    enum CodingKeys: String, CodingKey {
        case frontDefault = "front_default"
        case frontShiny = "front_shiny"
    }
}

struct TypeEntry: Codable, Identifiable {
    var id: String { type.name }
    let type: TypeName
}

struct TypeName: Codable { let name: String }

struct StatEntry: Codable, Identifiable {
    var id: String { stat.name }
    let baseStat: Int
    let stat: StatName
    enum CodingKeys: String, CodingKey { case baseStat = "base_stat", stat }
}

struct StatName: Codable { let name: String }

struct TypeFilterResponse: Codable {
    let pokemon: [PokemonWrapper]
}

struct PokemonWrapper: Codable {
    let pokemon: PokemonRef
}
