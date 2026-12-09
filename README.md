# WatchQQ

Apple Watch 上的 QQ 群聊客户端。手表独立运行，不经过手机，直连你自己机器上的 OneBot 网关。
界面照着 watchOS 版微信做：会话列表、圆角气泡、未读红点、底部输入栏。

## 它是什么 / 不是什么

- **是**：一块能看群、看图片视频、听语音、发表情、发语音、@提醒、撤回的手表 App。
- **不是**：表上直接登录 QQ 的客户端。QQ 没有给第三方开放手表端登录协议，
  所以消息走的是你自己那台常开机器上的网关（NapCat / LLOneBot 之类，暴露 OneBot v11 的 `:3001`）。

## 需要的东西

1. 一台常开、和手表在同一局域网（或公网可达）的机器，跑着 OneBot v11 网关：
   - HTTP: `http://<host>:3001`
   - WebSocket: `ws://<host>:3001`
2. 手表上打开 App → 齿轮 → 填网关地址（和可选 token）→ 连接。

## 功能

| 功能 | 说明 |
| --- | --- |
| 会话列表 | 群 + 好友，按未读和时间排序 |
| 消息 | 文字、@、表情、图片、视频、语音 |
| 发文字 | 表盘键盘 / 手写 / 语音输入 |
| 发语音 | 内录 AAC，转 base64 后端发送 |
| 发表情 | QQ face 表情（表上用 emoji 近似显示） |
| 翻历史 | 「更早的消息」按 `message_seq` 分页 |
| 撤回 | 长按自己发的消息 |
| 未读 | 后台收到消息记数，进会话清零 |

## 构建

```bash
brew install xcodegen
bash scripts/build.sh          # 产出 dist/WatchQQ-unsigned.ipa
```

或直接推 main，由 GitHub Actions 构建（`.github/workflows/build.yml`），
产物是 **unsigned**，需要用 Sideloadly / AltStore 用自己的 Apple ID 重签后安装。

安装后首次运行：设置 → 通用 → VPN 与设备管理 → 信任你的开发者证书。

## 性能取向

- 列表用 `LazyVStack`，图片按需加载并缓存 URL，避免一次性解码。
- 事件流只处理 `post_type == message`，解析在后台线程完成后再上主线程更新 UI。
- 气泡只用圆角矩形 + 纯色，不加阴影/模糊，滚动稳定在 60fps 附近。
- 断线按 2s→20s 退避重连，不会持续唤醒无线电。
