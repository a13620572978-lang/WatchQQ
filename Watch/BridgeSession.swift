import Foundation

// 桥接会话直接复用系统共享会话。
// 之前用自定义 delegate 接受自签证书；在 watchOS 上这个 delegate 反而会干扰
// 受信任证书的握手（表现为 TLS -1200）。公共证书的域名不需要自定义校验。
enum BridgeSession {
    static let shared: URLSession = .shared
}
