import SwiftUI
import BudsCore

struct NoiseHelpPopover: View {
    @State private var isPresented = false

    var body: some View {
        Button {
            isPresented.toggle()
        } label: {
            Image(systemName: "info.circle")
                .font(.system(size: 14))
                .foregroundStyle(.secondary)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L10n.t("降噪说明"))
        .popover(isPresented: $isPresented, arrowEdge: .trailing) {
            VStack(alignment: .leading, spacing: PanelDesignTokens.spacing12) {
                Text(L10n.t("降噪说明"))
                    .font(.headline)

                helpItem(L10n.t("降噪"), detail: L10n.t("降低环境噪声。"))
                helpItem(L10n.t("通透"), detail: L10n.t("让周围声音自然进入。"))
                helpItem(L10n.t("关闭"), detail: L10n.t("关闭主动降噪与通透模式。"))
            }
            .padding(PanelDesignTokens.spacing16)
            .frame(width: 260)
        }
    }

    private func helpItem(_ title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.callout.weight(.medium))
            Text(detail)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
