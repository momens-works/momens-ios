import SwiftUI

struct BriefDropdown: View {
    let items: [BriefSignalItemUiModel]
    let hasMore: Bool
    let canLoadMore: Bool
    let isExpanded: Bool
    let onExpandedChange: (Bool) -> Void
    let onLoadMore: () -> Void

    @State private var rowsHeight: CGFloat?
    @State private var extraHeight: CGFloat?
    @State private var leadingExtraHeight: CGFloat?

    private static let maxVisibleCount = 3
    private static let maxExpandedVisibleCount = 5
    private static let contentVerticalPadding: CGFloat = 16
    private static let rowSpacing: CGFloat = 12
    private static let toggleAnimation: Animation = .spring(response: 0.3, dampingFraction: 1)

    private var defaultItems: [BriefSignalItemUiModel] {
        Array(items.prefix(Self.maxVisibleCount))
    }

    private var expandableItems: [BriefSignalItemUiModel] {
        Array(items.dropFirst(Self.maxVisibleCount))
    }

    private var leadingExtraItems: [BriefSignalItemUiModel] {
        Array(expandableItems.prefix(Self.maxExpandedVisibleCount - Self.maxVisibleCount))
    }

    private var overflowItems: [BriefSignalItemUiModel] {
        Array(items.dropFirst(Self.maxExpandedVisibleCount))
    }

    private var showToggleButton: Bool {
        hasMore || isExpanded || items.count > Self.maxVisibleCount
    }

    private var isScrollable: Bool {
        items.count > Self.maxExpandedVisibleCount
    }

    private var viewportHeight: CGFloat? {
        guard let rowsHeight, let leadingExtraHeight else { return nil }
        return rowsHeight + (isExpanded ? leadingExtraHeight : 0) + Self.contentVerticalPadding * 2
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: Self.rowSpacing) {
                        ForEach(defaultItems) { BriefDropdownRow(item: $0) }
                    }
                    .onGeometryChange(
                        for: CGFloat.self,
                        of: { $0.size.height },
                        action: { rowsHeight = $0 }
                    )

                    expandableRows
                        .onGeometryChange(
                            for: CGFloat.self,
                            of: { $0.size.height },
                            action: { extraHeight = $0 }
                        )
                        .frame(height: isExpanded ? extraHeight : 0, alignment: .top)
                        .clipped()
                        .opacity(isExpanded ? 1 : 0)
                        .accessibilityHidden(!isExpanded)

                    if isExpanded && canLoadMore {
                        Color.clear
                            .frame(height: 1)
                            .onAppear(perform: onLoadMore)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, Self.contentVerticalPadding)
            }
            .frame(height: viewportHeight)
            .scrollDisabled(!isScrollable)
            .scrollBounceBehavior(.basedOnSize)

            if showToggleButton {
                Rectangle()
                    .fill(MomensColor.gray100)
                    .frame(height: 1)

                toggleButton
            }
        }
        .background(MomensColor.white, in: .rect(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(MomensColor.gray100, lineWidth: 1)
        }
    }

    private var expandableRows: some View {
        VStack(alignment: .leading, spacing: Self.rowSpacing) {
            VStack(alignment: .leading, spacing: Self.rowSpacing) {
                ForEach(leadingExtraItems) { BriefDropdownRow(item: $0) }
            }
            .padding(.top, expandableItems.isEmpty ? 0 : Self.rowSpacing)
            .onGeometryChange(
                for: CGFloat.self,
                of: { $0.size.height },
                action: { leadingExtraHeight = $0 }
            )

            ForEach(overflowItems) { BriefDropdownRow(item: $0) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var toggleButton: some View {
        HStack(spacing: 2) {
            Text(isExpanded ? "접기" : "더보기")
                .momensFont(.captionB11)
                .contentTransition(.identity)

            Image("ic_next")
                .renderingMode(.template)
                .resizable()
                .frame(width: 16, height: 16)
                .rotationEffect(.degrees(isExpanded ? 270 : 90))
        }
        .foregroundStyle(MomensColor.gray400)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .contentShape(.rect)
        .onTapGesture {
            withAnimation(Self.toggleAnimation) {
                onExpandedChange(!isExpanded)
            }
        }
        .accessibilityAddTraits(.isButton)
    }
}

private struct BriefDropdownRow: View {
    let item: BriefSignalItemUiModel

    var body: some View {
        HStack(spacing: 8) {
            MomensDot(size: 6, color: item.type.color)

            Text(item.title)
                .momensFont(.captionB11)
                .foregroundStyle(MomensColor.gray800)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct BriefDropdownPreviewCase: View {
    let title: String
    let items: [BriefSignalItemUiModel]
    @State var isExpanded: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .momensFont(.captionB11)
                .foregroundStyle(MomensColor.gray800)

            BriefDropdown(
                items: items,
                hasMore: false,
                canLoadMore: false,
                isExpanded: isExpanded,
                onExpandedChange: { isExpanded = $0 },
                onLoadMore: {}
            )
        }
    }
}

private struct BriefDropdownPreview: View {
    private let items = [
        BriefSignalItemUiModel(id: "1", type: .decision, title: "소셜 로그인은 MVP 범위에서 제외"),
        BriefSignalItemUiModel(id: "2", type: .decision, title: "회원가입 MVP 범위 1차 확정"),
        BriefSignalItemUiModel(id: "3", type: .risk, title: "Android13+ 권한 요청 플로우 이탈 가능성"),
        BriefSignalItemUiModel(id: "4", type: .question, title: "푸시 알림 정책 논의 필요"),
        BriefSignalItemUiModel(id: "5", type: .question, title: "로그인 유지 기간 결정 필요"),
        BriefSignalItemUiModel(id: "6", type: .change, title: "온보딩 화면 순서 변경"),
        BriefSignalItemUiModel(id: "7", type: .risk, title: "이메일 인증 메일 지연 가능성"),
        BriefSignalItemUiModel(id: "8", type: .change, title: "회원가입 입력 항목 축소")
    ]

    var body: some View {
        VStack(spacing: 24) {
            BriefDropdownPreviewCase(
                title: "3개 이하 - 더보기 없음",
                items: Array(items.prefix(3)),
                isExpanded: false
            )

            BriefDropdownPreviewCase(
                title: "4~5개 - 펼치면 전부 표시",
                items: Array(items.prefix(5)),
                isExpanded: true
            )

            BriefDropdownPreviewCase(
                title: "6개 이상 - 5개 표시 후 스크롤",
                items: items,
                isExpanded: true
            )
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(MomensColor.gray200)
    }
}

#Preview("BriefDropdown") {
    BriefDropdownPreview()
}
