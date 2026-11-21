import SwiftUI

struct HorizontalRulerPicker: View {
    @Binding var selection: Int
    private let values = Array(stride(from: 5, through: 120, by: 5))
    private let impact = UIImpactFeedbackGenerator(style: .light)
    @State private var isReady = false

    var body: some View {
        GeometryReader { containerGeo in
            let containerWidth = containerGeo.size.width
            let centerMidX = containerWidth / 2
            let sidePadding = max(0, centerMidX - 20)

            ZStack {
                // Visual Center Indicator
                Rectangle()
                    .fill(Color.primary)
                    .frame(width: 2, height: 60)
                    .offset(y: 10)
                    .zIndex(1)

                ScrollViewReader { proxy in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 35) {
                            ForEach(values, id: \.self) { val in
                                GeometryReader { itemGeo in
                                    let midX = itemGeo.frame(in: .named("rulerCoordinateSpace")).midX
                                    let distance = abs(midX - centerMidX)
                                    let isSelected = isReady ? (distance < 20) : (val == selection)

                                    VStack(spacing: 12) {
                                        Text("\(val)")
                                            .font(.system(size: 22, weight: .bold))
                                            .scaleEffect(isSelected ? 1.2 : 1.0)

                                        Rectangle()
                                            .fill(isSelected ? Color.primary : Color.primary.opacity(0.2))
                                            .frame(width: 2, height: isSelected ? 45 : 30)
                                    }
                                    .foregroundStyle(isSelected ? Color.primary : Color.secondary)
                                    .onChange(of: midX) { _ in
                                        guard isReady else { return }
                                        if distance < 20 && selection != val {
                                            selection = val
                                            impact.impactOccurred()
                                        }
                                    }
                                }
                                .frame(width: 40)
                                .id(val)
                            }
                        }
                        .padding(.horizontal, sidePadding)
                    }
                    .coordinateSpace(name: "rulerCoordinateSpace")
                    .frame(height: 100)
                    .onAppear {
                        impact.prepare()
                        isReady = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                            proxy.scrollTo(selection, anchor: .center)
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                isReady = true
                            }
                        }
                    }
                    .onDisappear {
                        isReady = false
                    }
                }
            }
        }
        .frame(height: 100)
    }
}

#Preview {
    @State var selection = 25
    return HorizontalRulerPicker(selection: $selection)
}
