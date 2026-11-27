import SwiftUI
import OctopusCore

struct ServiceIconView: View {
    let icon: IconSpec
    let name: String
    var size: CGFloat = 22

    @Environment(\.colorScheme) private var colorScheme
    private var faviconCache: FaviconCache { FaviconCache.shared }

    var body: some View {
        ZStack {
            switch icon.kind {
            case .brand:
                brandBadge(id: icon.value)
            case .emoji:
                Text(icon.value.isEmpty ? "📦" : icon.value)
                    .font(.system(size: size * 0.78))
            case .sfSymbol:
                RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                    .fill(Color(hex: icon.tintHex).opacity(colorScheme == .dark ? 0.28 : 0.14))
                    .overlay(
                        Image(systemName: icon.value.isEmpty ? "creditcard.fill" : icon.value)
                            .font(.system(size: size * 0.52, weight: .semibold))
                            .foregroundStyle(Color(hex: icon.tintHex))
                    )
            case .favicon:
                if let img = faviconCache.image(for: icon.value) {
                    Image(nsImage: img)
                        .resizable()
                        .interpolation(.high)
                        .aspectRatio(contentMode: .fit)
                        .frame(width: size * 0.88, height: size * 0.88)
                        .clipShape(RoundedRectangle(cornerRadius: size * 0.24, style: .continuous))
                } else {
                    initialBadge(letter: String(name.prefix(1)).uppercased(), hex: icon.tintHex)
                }
            }
        }
        .frame(width: size, height: size)
    }

    @ViewBuilder
    private func brandBadge(id: String) -> some View {
        switch id.lowercased() {
        case "netflix":
            Text("N")
                .font(.system(size: size * 0.80, weight: .black, design: .rounded))
                .foregroundStyle(Color(hex: "#E50914"))
        case "claude":
            Image(systemName: "sun.max.fill")
                .font(.system(size: size * 0.74, weight: .bold))
                .foregroundStyle(Color(hex: "#D97757"))
        case "adobe":
            pillMonogram("A", hex: "#FF0000")
        case "apple", "icloud":
            Image(systemName: "apple.logo")
                .font(.system(size: size * 0.76, weight: .medium))
                .foregroundStyle(colorScheme == .dark ? Color.white.opacity(0.92) : Color(hex: "#52525B"))
        case "cursor":
            Image(systemName: "cube.fill")
                .font(.system(size: size * 0.70, weight: .semibold))
                .foregroundStyle(colorScheme == .dark ? Color.white.opacity(0.92) : Color(hex: "#27272A"))
        case "openai", "chatgpt":
            Image(systemName: "sparkle")
                .font(.system(size: size * 0.74, weight: .bold))
                .foregroundStyle(Color(hex: "#10A37F"))
        case "slack":
            Image(systemName: "number.square.fill")
                .font(.system(size: size * 0.78, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "#36C5F0"), Color(hex: "#2EB67D"), Color(hex: "#ECB22E"), Color(hex: "#E01E5A")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        case "figma":
            Image(systemName: "square.grid.2x2.fill")
                .font(.system(size: size * 0.72, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "#F24E1E"), Color(hex: "#A259FF"), Color(hex: "#1ABCFE"), Color(hex: "#0ACF83")],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        case "spotify":
            Image(systemName: "waveform.circle.fill")
                .font(.system(size: size * 0.80))
                .foregroundStyle(Color(hex: "#1DB954"))
        case "youtube":
            Image(systemName: "play.rectangle.fill")
                .font(.system(size: size * 0.76))
                .foregroundStyle(Color(hex: "#FF0000"))
        case "github":
            Image(systemName: "chevron.left.forwardslash.chevron.right")
                .font(.system(size: size * 0.56, weight: .bold))
                .foregroundStyle(colorScheme == .dark ? .white : Color(hex: "#181717"))
        case "notion":
            pillMonogram("N", hex: colorScheme == .dark ? "#3F3F46" : "#18181B")
        case "perplexity":
            Image(systemName: "asterisk.circle.fill")
                .font(.system(size: size * 0.78))
                .foregroundStyle(Color(hex: "#20808D"))
        case "1password":
            Image(systemName: "key.fill")
                .font(.system(size: size * 0.68, weight: .bold))
                .foregroundStyle(Color(hex: "#0094F5"))
        case "raycast":
            Image(systemName: "bolt.circle.fill")
                .font(.system(size: size * 0.78))
                .foregroundStyle(Color(hex: "#FF6363"))
        case "setapp":
            Image(systemName: "square.stack.3d.up.fill")
                .font(.system(size: size * 0.72))
                .foregroundStyle(Color(hex: "#E09F7D"))
        case "dropbox":
            Image(systemName: "shippingbox.fill")
                .font(.system(size: size * 0.70))
                .foregroundStyle(Color(hex: "#0061FF"))
        case "microsoft":
            Image(systemName: "square.grid.2x2.fill")
                .font(.system(size: size * 0.72))
                .foregroundStyle(Color(hex: "#0078D4"))
        case "linear":
            Image(systemName: "circle.lefthalf.filled")
                .font(.system(size: size * 0.76))
                .foregroundStyle(Color(hex: "#5E6AD2"))
        case "x":
            Text("𝕏")
                .font(.system(size: size * 0.76, weight: .bold))
                .foregroundStyle(colorScheme == .dark ? .white : Color(hex: "#111827"))
        case "bilibili":
            pillMonogram("B", hex: "#FB7299")
        case "netease":
            Image(systemName: "music.note.list")
                .font(.system(size: size * 0.68, weight: .bold))
                .foregroundStyle(Color(hex: "#C20C0C"))
        case "qqmusic":
            Image(systemName: "music.note.house.fill")
                .font(.system(size: size * 0.70))
                .foregroundStyle(Color(hex: "#31C27C"))
        case "iqiyi":
            pillMonogram("Q", hex: "#00BE06")
        case "tencentvideo":
            Image(systemName: "play.circle.fill")
                .font(.system(size: size * 0.78))
                .foregroundStyle(Color(hex: "#FF6A00"))
        case "wps":
            pillMonogram("W", hex: "#E63946")
        case "baidu":
            Image(systemName: "icloud.fill")
                .font(.system(size: size * 0.72))
                .foregroundStyle(Color(hex: "#2932E1"))
        case "jd":
            pillMonogram("京", hex: "#E1251B")
        case "taobao":
            pillMonogram("88", hex: "#FF5000")
        default:
            initialBadge(letter: String(name.prefix(1)).uppercased(), hex: icon.tintHex)
        }
    }

    private func pillMonogram(_ text: String, hex: String) -> some View {
        RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
            .fill(Color(hex: hex))
            .overlay(
                Text(text)
                    .font(.system(size: text.count > 1 ? size * 0.42 : size * 0.54, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
            )
    }

    private func initialBadge(letter: String, hex: String) -> some View {
        RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
            .fill(Color(hex: hex))
            .overlay(
                Text(letter.isEmpty ? "•" : letter)
                    .font(.system(size: size * 0.54, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            )
    }
}
