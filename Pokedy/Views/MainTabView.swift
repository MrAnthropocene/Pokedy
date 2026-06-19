//
//  MainTabView.swift
//  Pokedy
//
//  Created by Saul Herrera on 6/14/26.
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var gachaManager = GachaManager()
    @StateObject private var scoreManager = ScoreManager()
    var body: some View {
        TabView {
          
            PokemonListView()
                .tabItem {
                    Label("Pokedex", systemImage: "list.bullet.clipboard.fill")
                }
            
            ObtainedPokemonView()
                .tabItem {
                    Label("Bill PC", systemImage: "desktopcomputer")
                }
            
            GamesHubView()
                .tabItem {
                    Label("Games", systemImage: "gamecontroller.fill")
                }
            PokemonGachaView()
                .tabItem {
                    Label("Hatching", systemImage: "atom")
                }
        }
        .environmentObject(gachaManager)
        .environmentObject(scoreManager)
    }
}
