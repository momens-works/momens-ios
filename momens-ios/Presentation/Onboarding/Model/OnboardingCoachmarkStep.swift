import SwiftUI

enum OnboardingCoachmarkStep: Hashable, CaseIterable {
    case signalTitle
    case signalCard

    var highlightInsets: EdgeInsets {
        switch self {
        case .signalTitle: EdgeInsets(top: 6, leading: 4, bottom: 6, trailing: 0)
        case .signalCard: EdgeInsets()
        }
    }

    var title: String {
        switch self {
        case .signalTitle: "오늘 확인해야 할 시그널"
        case .signalCard: "시그널카드"
        }
    }

    var description: AttributedString {
        switch self {
        case .signalTitle:
            var text = AttributedString(
                "Momens는 프로젝트의 의사결정에 영향을\n줄 수 있는 변화를 실시간으로 포착하여 알려드려요."
            )
            if let range = text.range(of: "프로젝트의 의사결정에 영향") {
                text[range].foregroundColor = MomensColor.primary100
            }
            return text

        case .signalCard:
            return AttributedString(
                "각 카드에는 유형(Risk/Decision/Question/Change), 제목, 영향 범위가 표시돼요. "
                    + "탭하면 상세내용을 확인할 수 있어요."
            )
        }
    }

    var pageText: String {
        switch self {
        case .signalTitle: "1/2"
        case .signalCard: "2/2"
        }
    }

    var buttonText: String {
        switch self {
        case .signalTitle: "다음"
        case .signalCard: "완료"
        }
    }
}
