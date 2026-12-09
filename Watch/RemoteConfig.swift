import Foundation
import Observation

/// 服务端下发的可变配置：地址、开关、文案。
/// 只要能连上任意一个 endpoint，就顺手把最新配置拉下来，下一次启动即生效。
struct RemoteConfig: Codable, Sendable {
    struct Features: Codable, Sendable {
        var voice: Bool
        var stickers: Bool
        var images: Bool
        var transcribe: Bool
    }

    struct Texts: Codable, Sendable {
        var emptyTitle: String
        var connectFailed: String
    }

    var endpoints: [String]
    var features: Features
    var texts: Texts

    static let bundled = RemoteConfig(
        endpoints: [
            "http://v6.watchqq-nany.asia:3003",
            "http://[2409:8a55:c8d4:5dc0:2e0:4cff:fe68:f5a]:3003",
            "http://wq.watchqq-nany.asia",
            "https://wq.watchqq-nany.asia",
        ],
        features: Features(voice: true, stickers: true, images: true, transcribe: true),
        texts: Texts(emptyTitle: "还没有会话", connectFailed: "连不上网关")
    )
}

@MainActor
@Observable
final class RemoteConfigStore {
    static let shared = RemoteConfigStore()
    private static let key = "watchqq.remoteConfig"

    var config: RemoteConfig
    var updatedAt: String = ""

    private init() {
        if let data = UserDefaults.standard.data(forKey: Self.key),
           let saved = try? JSONDecoder().decode(RemoteConfig.self, from: data) {
            config = saved
        } else {
            config = .bundled
        }
    }

    /// 连上桥接后调用；失败就保持旧配置，绝不阻塞启动。
    func refresh(base: String) async {
        guard let url = URL(string: base + "/config") else { return }
        var request = URLRequest(url: url)
        request.timeoutInterval = 8
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else { return }
            let fresh = try JSONDecoder().decode(RemoteConfig.self, from: data)
            guard !fresh.endpoints.isEmpty else { return }
            config = fresh
            UserDefaults.standard.set(data, forKey: RemoteConfigStore.key)
            updatedAt = Date().formatted(date: .omitted, time: .shortened)
        } catch {
            // 静默：热更新失败不影响连接
        }
    }

    func feature(_ keyPath: KeyPath<RemoteConfig.Features, Bool>) -> Bool {
        config.features[keyPath: keyPath]
    }
}

extension RemoteConfigStore {
    /// 内置地址永远在前：远端 /config 只补充，避免旧缓存把新地址挡在外面
    var orderedEndpoints: [String] {
        var seen = Set<String>()
        var list: [String] = []
        for candidate in RemoteConfig.bundled.endpoints + config.endpoints {
            let trimmed = candidate.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty, !seen.contains(trimmed) else { continue }
            seen.insert(trimmed)
            list.append(trimmed)
        }
        return list
    }
}

enum EndpointDiscovery {
    /// 用 DoH 查 _wq.<域名> 的 TXT，拿到当天 ngrok 地址
    static func discoverEndpoint() async -> String? {
        guard let url = URL(string: "https://cloudflare-dns.com/dns-query?name=_wq.watchqq-nany.asia&type=TXT") else { return nil }
        var request = URLRequest(url: url)
        request.setValue("application/dns-json", forHTTPHeaderField: "accept")
        request.timeoutInterval = 8
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let answers = root["Answer"] as? [[String: Any]] else { return nil }
            for item in answers {
                guard let raw = item["data"] as? String else { continue }
                let url = raw.trimmingCharacters(in: CharacterSet(charactersIn: "\""))
                if url.hasPrefix("http") { return url }
            }
        } catch { }
        return nil
    }
}
