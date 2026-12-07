import SwiftUI

struct BriefSignalSummary: View {
    let count: Int
    let summary: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            MomensSectionTitle("시그널 요약", style: .bold, detail: "\(count)")

            Text(count == 0 ? "시그널 요약이 존재하지 않습니다" : summary)
                .foregroundStyle(MomensColor.gray700)
                .momensFont(.bodyM12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(MomensColor.white, in: .rect(cornerRadius: 8))
        }
    }
}

#Preview("BriefSignalSummary") {
    BriefSignalSummary(
        count: 6,
        summary: "Android 권한 요청 이슈가 발견되었으며, 소셜 로그인은 MVP 범위에서 제외되었습니다. "
            + "이메일 회원가입과 온보딩 이탈 개선이 우선적으로 필요합니다."
    )
        .padding(16)
        .background(MomensColor.uiBackground)
}

#Preview("BriefSignalSummary - Empty") {
    BriefSignalSummary(count: 0, summary: "")
        .padding(16)
        .background(MomensColor.uiBackground)
}
