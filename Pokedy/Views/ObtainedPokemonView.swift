import SwiftUI

struct ObtainedPokemonView: View {
    @EnvironmentObject var gachaManager: GachaManager
    
    @State private var searchText = ""
    @State private var selectedType = "all"
    
    @State private var pokemonDetails: [Int: PokemonDetail] = [:]
    @State private var isLoading = false
    
    let pokemonTypes = ["all", "normal", "fire", "water", "grass", "electric", "ice", "fighting", "poison", "ground", "flying", "psychic", "bug", "rock", "ghost", "dragon", "dark", "steel", "fairy"]
    
    let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]
    
    var filteredPokemonIDs: [Int] {
        let uniqueSortedIDs = Array(Set(gachaManager.obtainedPokemonIDs)).sorted()
        
        return uniqueSortedIDs.filter { id in
            guard let detail = pokemonDetails[id] else {
                return searchText.isEmpty && selectedType == "all"
            }
            
            let matchesType = selectedType == "all" || detail.types.contains(where: { $0.type.name.lowercased() == selectedType })
            let matchesSearch = searchText.isEmpty || String(id).contains(searchText)
            
            return matchesType && matchesSearch
        }
    }
    
    var body: some View {
        NavigationView {
            Group {
                if filteredPokemonIDs.isEmpty {
                    VStack {
                        Spacer()
                        Image(systemName: "archivebox")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text("No Pokémon found")
                            .foregroundColor(.secondary)
                            .padding()
                        Spacer()
                    }
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(filteredPokemonIDs, id: \.self) { id in
                                let detail = pokemonDetails[id]
                                let primaryType = detail?.types.first?.type.name.lowercased() ?? "normal"
                                
                                VStack(spacing: 4) {
                                    Text("#\(id)")
                                        .font(.caption2.bold())
                                        .foregroundColor(.white.opacity(0.8))
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(.leading, 6)
                                        .padding(.top, 4)
                                    
                                    if let detail = detail {
                                        AsyncImage(url: URL(string: detail.sprites.frontDefault ?? "")) { image in
                                            image.resizable()
                                        } placeholder: {
                                            ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        }
                                        .frame(width: 50, height: 50)
                                    } else {
                                        ProgressView()
                                            .frame(width: 50, height: 50)
                                    }
                                }
                                .frame(height: 75)
                                .background(Color.colorForType(primaryType))
                                .cornerRadius(12)
                                .shadow(radius: 2)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 10)
                    }
                    .refreshable {
                        self.pokemonDetails.removeAll()
                        await loadAllObtainedDetails()
                    }
                }
            }
            .navigationTitle("Bill's PC")
            .searchable(text: $searchText, prompt: "Search by ID")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        ForEach(pokemonTypes, id: \.self) { type in
                            Button(action: {
                                selectedType = type
                            }) {
                                if selectedType == type {
                                    Label(type == "all" ? "All Types" : type.capitalized, systemImage: "checkmark")
                                } else {
                                    Text(type == "all" ? "All Types" : type.capitalized)
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .font(.title2)
                            .foregroundColor(selectedType == "all" ? .gray : Color.colorForType(selectedType))
                    }
                }
            }
            .task {
                await loadAllObtainedDetails()
            }
        }
    }
    
    private func loadAllObtainedDetails() async {
        guard !isLoading else { return }
        isLoading = true
        
        for id in gachaManager.obtainedPokemonIDs {
            if pokemonDetails[id] == nil {
                let urlString = "https://pokeapi.co/api/v2/pokemon/\(id)/"
                guard let url = URL(string: urlString) else { continue }
                
                do {
                    let (data, _) = try await URLSession.shared.data(from: url)
                    let detail = try JSONDecoder().decode(PokemonDetail.self, from: data)
                    await MainActor.run {
                        self.pokemonDetails[id] = detail
                    }
                } catch {
                    print("Error cargando mosaico ID \(id): \(error)")
                }
            }
        }
        isLoading = false
    }
}
