import SwiftUI

struct Imagem: View {
    let caminho: String?
    var body: some View {
        Color.gray.opacity(0.2)
            .overlay {
                AsyncImage(url: API.url(caminho)) { imagem in
                    imagem.resizable().scaledToFill()
                } placeholder: {
                    Color.clear
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct CatalogoView: View {
    @State private var jogos: [Resumo] = []
    @State private var busca = ""
    @State private var erro: String?
    @State private var carregando = true

    private var filtrados: [Resumo] {
        busca.isEmpty ? jogos : jogos.filter { $0.title.localizedCaseInsensitiveContains(busca) }
    }

    var body: some View {
        NavigationStack {
            List(filtrados) { j in
                NavigationLink {
                    JogoView(id: j.id)
                } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        Imagem(caminho: j.bannerUrl ?? j.coverUrl).frame(height: 160)
                        Text(j.title).font(.headline)
                        Text(j.subtitle ?? "").font(.subheadline).foregroundStyle(.secondary)
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Shadow Hub")
            .searchable(text: $busca, prompt: "Buscar jogo")
            .overlay {
                if carregando {
                    ProgressView()
                } else if let erro {
                    VStack(spacing: 12) {
                        Text(erro).multilineTextAlignment(.center)
                        Button("Tentar de novo") { Task { await carregar() } }
                    }
                    .padding()
                }
            }
            .refreshable { await carregar() }
            .task { await carregar() }
        }
    }

    private func carregar() async {
        erro = nil
        do {
            jogos = try await API.jogos()
        } catch {
            erro = "Não foi possível carregar o catálogo. \(error.localizedDescription)"
        }
        carregando = false
    }
}

struct JogoView: View {
    let id: String
    @State private var jogo: Jogo?
    @State private var erro: String?

    var body: some View {
        ScrollView {
            if let jogo {
                VStack(alignment: .leading, spacing: 16) {
                    Imagem(caminho: jogo.bannerUrl).frame(height: 200)
                    Text(jogo.title).font(.largeTitle.bold())
                    Text([jogo.developer, jogo.genre, jogo.originalPlatform].compactMap { $0 }.joined(separator: ", "))
                        .foregroundStyle(.secondary)
                    Text(jogo.description ?? "")
                    ScrollView(.horizontal) {
                        HStack {
                            ForEach(Array((jogo.screenshots ?? []).enumerated()), id: \.offset) { item in
                                Imagem(caminho: item.element.valor).frame(width: 260, height: 146)
                            }
                        }
                    }
                    ForEach(jogo.releases ?? []) { v in
                        VStack(alignment: .leading) {
                            Text("Versão \(v.versionName ?? "") \(v.channel ?? "")").font(.headline)
                            Text(v.notes ?? "").font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                }
                .padding()
            } else {
                Text(erro ?? "Carregando…").padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .task {
            do {
                jogo = try await API.jogo(id)
            } catch {
                erro = "Não foi possível abrir o jogo. Volte e tente de novo."
            }
        }
    }
}
