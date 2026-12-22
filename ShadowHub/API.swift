import Foundation

struct Resumo: Decodable, Identifiable {
    let id: String
    let title: String
    let subtitle, coverUrl, bannerUrl: String?
}

struct Versao: Decodable, Identifiable {
    let id: String
    let versionName, channel, notes: String?
}

struct Texto: Decodable {
    let valor: String?
    init(from decoder: Decoder) throws {
        valor = try? decoder.singleValueContainer().decode(String.self)
    }
}

struct Jogo: Decodable {
    let title: String
    let description, developer, genre, originalPlatform, bannerUrl: String?
    let screenshots: [Texto]?
    let releases: [Versao]?
}

enum API {
    static let servidor = URL(string: "https://shadow-hub.shadow-hub-servidor.workers.dev")!

    static func url(_ caminho: String?) -> URL? {
        guard let caminho, !caminho.isEmpty else { return nil }
        return URL(string: caminho, relativeTo: servidor)
    }

    static func jogos() async throws -> [Resumo] {
        try await buscar("v1/games", chaves: ["games", "items"])
    }

    static func jogo(_ id: String) async throws -> Jogo {
        try await buscar("v1/games/\(id)", chaves: ["game"])
    }

    private static func buscar<T: Decodable>(_ caminho: String, chaves: [String]) async throws -> T {
        let (dados, resposta) = try await URLSession.shared.data(from: servidor.appendingPathComponent(caminho))
        guard (resposta as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        if let objeto = try? JSONSerialization.jsonObject(with: dados) as? [String: Any] {
            for chave in chaves {
                if let parte = objeto[chave], JSONSerialization.isValidJSONObject(parte) {
                    return try JSONDecoder().decode(T.self, from: JSONSerialization.data(withJSONObject: parte))
                }
            }
        }
        return try JSONDecoder().decode(T.self, from: dados)
    }
}
