//
//  PokemonImageView.swift
//  Pokedy
//
//  Created by Saul Herrera on 6/14/26.
//

import SwiftUI

struct PokemonImage: View {
    let url: String
    @StateObject private var loader: ImageLoader
    init(url: String) {
        self.url = url
        _loader = StateObject(wrappedValue: ImageLoader(urlString: url))
    }
    var body: some View {
        Group {
            if let uiImage = loader.image { Image(uiImage: uiImage).resizable().scaledToFit() }
            else { ProgressView() }
        }.task { await loader.load() }
    }
}
