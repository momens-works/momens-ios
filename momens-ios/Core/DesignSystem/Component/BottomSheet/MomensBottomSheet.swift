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
    ///
    /// 시트는 별도 호스팅 컨트롤러에 표시되므로 `@Environment` 값은 전달되지 않습니다.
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

    func body(content: Content) -> some View {
        content.background {
            // 화면의 상태 변경이 시트에도 반영되도록 콘텐츠를 여기서 만들어 전달합니다.
            MomensBottomSheetPresenter(
                isPresented: $isPresented,
                sheet: isPresented ? AnyView(sheet) : nil
            )
            .accessibilityHidden(true)
        }
    }

    private var sheet: some View {
        MomensBottomSheetContainer(
            showsDragHandle: showsDragHandle,
            content: sheetContent(),
            footer: sheetFooter()
        )
    }
}

struct MomensBottomSheetContainer<Content: View, Footer: View>: View {
    let showsDragHandle: Bool
    let content: Content
    let footer: Footer

    @Environment(\.bottomSheetHeightDidChange) private var heightDidChange

    var body: some View {
        MomensBottomSheetLayout {
            VStack(spacing: 0) {
                if showsDragHandle {
                    MomensDragHandle()
                }
            }
            .frame(maxWidth: .infinity)

            ScrollView {
                content
                    .frame(maxWidth: .infinity)
                    .onGeometryChange(for: CGFloat.self, of: { $0.size.height }, action: { _ in heightDidChange() })
            }
            .scrollBounceBehavior(.basedOnSize)

            VStack(spacing: 0) {
                footer
            }
            .frame(maxWidth: .infinity)
            .onGeometryChange(for: CGFloat.self, of: { $0.size.height }, action: { _ in heightDidChange() })
        }
        .contentShape(.rect)
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}

/// 손잡이, 본문, 하단 영역을 쌓습니다. 제안된 높이를 넘을 때만 본문을 줄입니다.
private struct MomensBottomSheetLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions().width
        let height = idealHeights(width: width, subviews: subviews).reduce(0, +)
        return CGSize(width: width, height: min(height, proposal.height ?? height))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var heights = idealHeights(width: bounds.width, subviews: subviews)
        heights[1] = max(0, bounds.height - heights[0] - heights[2])

        var y = bounds.minY
        for (subview, height) in zip(subviews, heights) {
            subview.place(
                at: CGPoint(x: bounds.minX, y: y),
                proposal: ProposedViewSize(width: bounds.width, height: height)
            )
            y += height
        }
    }

    private func idealHeights(width: CGFloat, subviews: Subviews) -> [CGFloat] {
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
    }
}

private struct BottomSheetHeightDidChangeKey: EnvironmentKey {
    static let defaultValue: () -> Void = {}
}

extension EnvironmentValues {
    var bottomSheetHeightDidChange: () -> Void {
        get { self[BottomSheetHeightDidChangeKey.self] }
        set { self[BottomSheetHeightDidChangeKey.self] = newValue }
    }
}

private struct MomensDragHandle: View {
    var body: some View {
        Capsule()
            .fill(MomensColor.gray100)
            .frame(width: 73, height: 3)
            .padding(.vertical, 16)
            .accessibilityHidden(true)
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
