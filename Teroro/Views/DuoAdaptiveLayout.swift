import SwiftUI

public struct DuoAdaptiveLayout<Content: View>: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @ContentBuilder private let content: (_ isDuo: Bool, _ isTrailingBar: Bool) -> Content

    public init(@ContentBuilder content: @escaping (_ isDuo: Bool, _ isTrailingBar: Bool) -> Content) {
        self.content = content
    }

    public var body: some View {
        if #available(iOS 27.1, *) {
            DuoToolbarVerticalEdgeReader(isCompactDuoByScene: isCompactDuo) { isDuo, isTrailingBar in
                content(isDuo, isTrailingBar)
            }
        } else {
            content(isCompactDuo, isCompactDuo)
        }
    }

    /// Проверяем, что экран находится в компактном режиме Duo (внешний дисплей)
    private var isCompactDuo: Bool {
        guard horizontalSizeClass == .compact else { return false }
        return Self.isDuoWindowScene
    }

    /// Определение геометрии сцены активного окна без привязки к идиоме устройства и UIScreen.main
    fileprivate static var isDuoWindowScene: Bool {
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap(\.windows)
            .first(where: \.isKeyWindow) else {
            return false
        }

        let windowSize = window.bounds.size
        guard windowSize.width > 0, windowSize.height > 0 else { return false }
        let ratio = max(windowSize.width, windowSize.height) / min(windowSize.width, windowSize.height)
        return ratio < 1.6
    }
}

@available(iOS 27.1, *)
private struct DuoToolbarVerticalEdgeReader<Content: View>: View {
    @Environment(\.toolbarVerticalEdge) private var toolbarVerticalEdge
    let isCompactDuoByScene: Bool
    @ContentBuilder let content: (_ isDuo: Bool, _ isTrailingBar: Bool) -> Content

    var body: some View {
        let isDuo = (toolbarVerticalEdge != nil) || isCompactDuoByScene
        let isTrailingBar = (toolbarVerticalEdge == .trailing) || (isCompactDuoByScene && toolbarVerticalEdge == nil)
        content(isDuo, isTrailingBar)
    }
}
