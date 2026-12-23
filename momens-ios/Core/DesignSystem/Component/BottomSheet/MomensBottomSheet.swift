import SwiftUI

extension View {
    func momensBottomSheet(
        isPresented: Binding<Bool>,
        showsDragHandle: Bool = true,
        @ViewBuilder content: @escaping () -> some View
    ) -> some View {
        modifier(
            MomensBottomSheetModifier(
                isPresented: isPresented,
                showsDragHandle: showsDragHandle,
                sheetContent: content
            )
        )
    }
}

private struct MomensBottomSheetModifier<SheetContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let showsDragHandle: Bool
    @ViewBuilder let sheetContent: () -> SheetContent

    @State private var dragOffset: CGFloat = 0
    @State private var sheetHeight: CGFloat = 0
    @State private var isMounted = false
    @State private var presentationID = UUID()
    @State private var isShown = false
    @State private var isDismissing = false
    private let presentationAnimation = Animation.spring(duration: 0.45, bounce: 0)
    private let dismissalAnimation = Animation.spring(duration: 0.3, bounce: 0)

    private static func clearFocus() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }

    func body(content: Content) -> some View {
        content.overlay {
            GeometryReader { geometry in
                ZStack(alignment: .bottom) {
                    if isMounted {
                        MomensColor.black.opacity(0.4)
                            .ignoresSafeArea()
                            .onTapGesture { dismissAnimated(hiddenOffset: hiddenOffset(in: geometry)) }
                            .opacity(isShown && !isDismissing ? 1 : 0)
                            .animation(presentationAnimation, value: isShown)

                        sheet(in: geometry)
                            .zIndex(1)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .onChange(of: isPresented, initial: true) { _, presented in
                    if presented {
                        presentationID = UUID()
                        isDismissing = false
                        dragOffset = 0
                        isMounted = true
                    } else if isMounted {
                        dismissAnimated(hiddenOffset: hiddenOffset(in: geometry))
                    }
                }
            }
            .allowsHitTesting(isMounted)
        }
    }

    private func sheet(in geometry: GeometryProxy) -> some View {
        let bottomInset = geometry.safeAreaInsets.bottom

        return sheetContent()
            .frame(maxWidth: .infinity)
            .padding(.top, showsDragHandle ? MomensDragHandle.height : 0)
            .background(alignment: .top) {
                ZStack(alignment: .top) {
                    MomensColor.white

                    if showsDragHandle {
                        MomensDragHandle()
                            .frame(maxWidth: .infinity)
                            .contentShape(Rectangle())
                            .gesture(dragGesture(hiddenOffset: hiddenOffset(in: geometry)))
                    }
                }
            }
            .clipShape(
                UnevenRoundedRectangle(
                    topLeadingRadius: 20,
                    topTrailingRadius: 20
                )
            )
            .background(alignment: .bottom) {
                MomensColor.white
                    .frame(height: bottomInset)
                    .offset(y: bottomInset)
            }
            .compositingGroup()
            .onGeometryChange(
                for: CGFloat.self,
                of: { $0.size.height },
                action: { sheetHeight = $0 }
            )
            .offset(y: isShown ? dragOffset : geometry.size.height)
            .animation(presentationAnimation, value: isShown)
            .task {
                do {
                    try await Task.sleep(for: .milliseconds(30))
                } catch {
                    return
                }
                guard isPresented && !isDismissing else { return }
                isShown = true
            }
    }

    private func hiddenOffset(in geometry: GeometryProxy) -> CGFloat {
        sheetHeight > 0 ? sheetHeight + geometry.safeAreaInsets.bottom : geometry.size.height
    }

    private func dragGesture(hiddenOffset: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 8, coordinateSpace: .global)
            .onChanged { value in
                dragOffset = max(0, value.translation.height)
            }
            .onEnded { value in
                if value.translation.height > 80 || value.predictedEndTranslation.height > 200 {
                    dismissAnimated(hiddenOffset: hiddenOffset)
                } else {
                    withAnimation(dismissalAnimation) { dragOffset = 0 }
                }
            }
    }

    private func dismissAnimated(hiddenOffset: CGFloat) {
        guard !isDismissing else { return }
        let dismissingPresentationID = presentationID
        Self.clearFocus()
        withAnimation(dismissalAnimation, completionCriteria: .removed) {
            dragOffset = hiddenOffset
            isDismissing = true
        } completion: {
            guard presentationID == dismissingPresentationID else { return }
            var transaction = Transaction(animation: nil)
            transaction.disablesAnimations = true
            withTransaction(transaction) {
                isPresented = false
                isMounted = false
                isShown = false
                dragOffset = 0
                isDismissing = false
            }
        }
    }
}

private struct MomensDragHandle: View {
    static let height: CGFloat = 35

    var body: some View {
        Capsule()
            .fill(MomensColor.gray100)
            .frame(width: 73, height: 3)
            .padding(.top, 16)
            .padding(.bottom, 16)
    }
}

private struct MomensBottomSheetPreview: View {
    @State private var isPresented = true

    var body: some View {
        MomensColor.uiBackground
            .ignoresSafeArea()
            .momensBottomSheet(isPresented: $isPresented) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 6) {
                        Text("PM")
                            .foregroundStyle(MomensColor.gray400)
                            .momensFont(.captionM11)

                        Circle()
                            .fill(MomensColor.gray500)
                            .frame(width: 2, height: 2)

                        Text("Copy policy")
                            .foregroundStyle(MomensColor.gray400)
                            .momensFont(.captionM11)
                    }

                    Text("회원가입 에러 메시지 정책 초안")
                        .foregroundStyle(MomensColor.gray900)
                        .momensFont(.bodyB16)

                    Text("회원가입의 MVP 완료율과 온보딩 품질에 영향을 줄 수 있습니다.")
                        .foregroundStyle(MomensColor.gray400)
                        .momensFont(.bodyM12)
                        .padding(.top, 16)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
    }
}

#Preview("MomensBottomSheet") {
    MomensBottomSheetPreview()
}
