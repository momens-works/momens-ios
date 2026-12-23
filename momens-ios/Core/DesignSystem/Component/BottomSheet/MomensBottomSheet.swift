import SwiftUI

extension View {
    func momensBottomSheet(
        isPresented: Binding<Bool>,
        showsDragHandle: Bool = true,
        @ViewBuilder content: @escaping () -> some View
    ) -> some View {
        momensBottomSheet(
            isPresented: isPresented,
            showsDragHandle: showsDragHandle,
            content: content,
            footer: { EmptyView() }
        )
    }

    /// `content`가 화면보다 길면 스크롤되고, `footer`는 항상 시트 하단에 고정됩니다.
    func momensBottomSheet(
        isPresented: Binding<Bool>,
        showsDragHandle: Bool = true,
        @ViewBuilder content: @escaping () -> some View,
        @ViewBuilder footer: @escaping () -> some View
    ) -> some View {
        modifier(
            MomensBottomSheetModifier(
                isPresented: isPresented,
                showsDragHandle: showsDragHandle,
                sheetContent: content,
                sheetFooter: footer
            )
        )
    }
}

private struct MomensBottomSheetModifier<SheetContent: View, SheetFooter: View>: ViewModifier {
    @Binding var isPresented: Bool
    let showsDragHandle: Bool
    @ViewBuilder let sheetContent: () -> SheetContent
    @ViewBuilder let sheetFooter: () -> SheetFooter

    @State private var contentHeight: CGFloat = 0
    @State private var footerHeight: CGFloat = 0

    private var handleHeight: CGFloat {
        showsDragHandle ? MomensDragHandle.height : 0
    }

    // detent 높이는 하단 safe area를 제외한 값이므로 safe area를 더하지 않습니다.
    private var detents: Set<PresentationDetent> {
        guard contentHeight > 0 else { return [.medium] }
        return [.height((handleHeight + contentHeight + footerHeight).rounded(.up))]
    }

    private static func clearFocus() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }

    func body(content: Content) -> some View {
        content.sheet(isPresented: $isPresented) {
            VStack(spacing: 0) {
                // 시트 높이에 영향받지 않도록 스크롤 안쪽의 콘텐츠 높이를 측정합니다.
                ScrollView {
                    sheetContent()
                        .frame(maxWidth: .infinity)
                        .onGeometryChange(
                            for: CGFloat.self,
                            of: { $0.size.height },
                            action: { contentHeight = $0 }
                        )
                }
                .scrollBounceBehavior(.basedOnSize)

                sheetFooter()
                    .frame(maxWidth: .infinity)
                    .onGeometryChange(
                        for: CGFloat.self,
                        of: { $0.size.height },
                        action: { footerHeight = $0 }
                    )
            }
            .padding(.top, handleHeight)
            .contentShape(.rect)
            .onTapGesture {
                Task { @MainActor in
                    Self.clearFocus()
                }
            }
            .presentationDetents(detents)
            .presentationDragIndicator(.hidden)
            .presentationCornerRadius(20)
            .presentationBackground(alignment: .top) {
                ZStack(alignment: .top) {
                    MomensColor.white

                    if showsDragHandle {
                        MomensDragHandle()
                    }
                }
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
            .padding(.vertical, 16)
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
