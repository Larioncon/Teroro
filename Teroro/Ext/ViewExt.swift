import SwiftUI

struct AdaptiveContentModifier: ViewModifier {
    var maxWidth: CGFloat

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: maxWidth)
            .frame(maxWidth: .infinity)
    }
}

extension View {
    func adaptiveContentWidth(max maxWidth: CGFloat = 480) -> some View {
        modifier(AdaptiveContentModifier(maxWidth: maxWidth))
    }

    var shouldCenterVertically: Bool {
        UIDevice.current.userInterfaceIdiom == .pad || UIDevice.current.userInterfaceIdiom == .mac
    }
    
    var screenWidth: CGFloat {
        UIScreen.main.bounds.width
    }

    var screenHeight: CGFloat {
        UIScreen.main.bounds.height
    }
    
    var isSmallScreen: Bool {
        screenHeight < 700
    }
    
    var adaptiveSpacing: CGFloat {
        if screenHeight < 700 { return 20 }
        if screenHeight < 740 { return 25 }
        return 40
    }
    
    var adaptivePaddingTop: CGFloat {
        if screenHeight < 700 { return 20 }
        if screenHeight < 740 { return 25 }
        return 75
    }

    var adaptivePaddingTopPW: CGFloat {
        if screenHeight < 700 { return 20 }
        if screenHeight < 740 { return 25 }
        return 0
    }  
}
