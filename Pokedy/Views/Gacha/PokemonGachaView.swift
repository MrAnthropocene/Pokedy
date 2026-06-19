import SwiftUI
internal import Combine

struct PokemonGachaView: View {
    @EnvironmentObject var scoreManager: ScoreManager
    @EnvironmentObject var gachaManager: GachaManager
    @State private var eggQuantity = 1
    
    let timer = Timer.publish(every: 5, on: .main, in: .common).autoconnect()
    
    let columns = [
        GridItem(.flexible(), spacing: 15),
        GridItem(.flexible(), spacing: 15),
        GridItem(.flexible(), spacing: 15)
    ]
    
    var body: some View {
        VStack(spacing: 20) {
            // MARK: - BALANCE
            VStack(spacing: 5) {
                Text("Balance")
                    .font(.caption)
                    .bold()
                    .foregroundColor(.secondary) // Se adapta al sistema
                Text("\(scoreManager.score) pts")
                    .font(.largeTitle.bold())
                    .foregroundColor(.purple)
            }
            .padding(.top)
            
            Divider()
            
            // MARK: - COMPRA DE HUEVOS
            VStack(spacing: 12) {
                Image("poke-egg")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 150, height: 150)
                
                HStack {
                    Text("Quantity:")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Picker("Quantity", selection: $eggQuantity) {
                        ForEach(1...5, id: \.self) { num in
                            Text("\(num)").tag(num)
                        }
                    }
                    .pickerStyle(.menu)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
                
                Button(action: {
                    gachaManager.buyEgg(scoreManager: scoreManager, quantity: eggQuantity)
                }) {
                    Text("Buy Egg (\(gachaManager.eggCost * eggQuantity) pts)")
                        .bold()
                        .foregroundColor(.black)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(scoreManager.score >= (gachaManager.eggCost * eggQuantity) ? Color.purple : Color.gray)
                        .cornerRadius(25)
                }
                .disabled(scoreManager.score < (gachaManager.eggCost * eggQuantity))
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(15)
            .padding(.horizontal)
            
            Text("Incubator")
                .font(.headline)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
            
            // MARK: - GRID 3x3 DE INCUBACIÓN
            ScrollView {
                LazyVGrid(columns: columns, spacing: 15) {
                    ForEach(0..<gachaManager.myEggs.count, id: \.self) { index in
                        EggCellView(egg: gachaManager.myEggs[index]) {
                            withAnimation(.spring()) {
                                gachaManager.hatchEgg(at: index)
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .onReceive(timer) { _ in
            gachaManager.objectWillChange.send()
        }
        .onDisappear {
            gachaManager.clearHatchedEggs()
        }
    }
}

// MARK: - COMPONENT
struct EggCellView: View {
    let egg: GachaEgg
    let onHatch: () -> Void
    
    @State private var pokemonImageUrl: String? = nil
    @State private var isLoading = false
    
    var body: some View {
        VStack {
            if egg.isHatched {
                if let urlString = pokemonImageUrl, let url = URL(string: urlString) {
                    AsyncImage(url: url) { image in
                        image.resizable()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(width: 85, height: 85)
                    .padding(4)
                } else if isLoading {
                    ProgressView()
                        .frame(width: 85, height: 85)
                        .padding(4)
                } else {
                    Image(systemName: "questionmark.circle")
                        .foregroundColor(.gray)
                        .frame(width: 85, height: 85)
                        .padding(4)
                }
            } else {
                Image("poke-egg")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 85, height: 85)
                    .padding(4)
                    .overlay(
                        Group {
                            if egg.isReady {
                                Text("❗").offset(x: 30, y: -30)
                            }
                        }
                    )
            }
        }
        .background(Color(.secondarySystemBackground)) 
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(egg.borderColor, lineWidth: 3)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            if egg.isReady && !egg.isHatched {
                onHatch()
                Task {
                    await fetchPokemonSprite()
                }
            }
        }
        .task {
            if egg.isHatched && pokemonImageUrl == nil {
                await fetchPokemonSprite()
            }
        }
    }
    
    private func fetchPokemonSprite() async {
        guard !isLoading else { return }
        isLoading = true
        let urlString = "https://pokeapi.co/api/v2/pokemon/\(egg.pokemonID)/"
        guard let url = URL(string: urlString) else {
            isLoading = false
            return
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let detail = try JSONDecoder().decode(PokemonDetail.self, from: data)
            
            await MainActor.run {
                self.pokemonImageUrl = egg.isShiny ? detail.sprites.frontShiny : detail.sprites.frontDefault
                self.isLoading = false
            }
        } catch {
            print("Error: \(error)")
            await MainActor.run { isLoading = false }
        }
    }
}
