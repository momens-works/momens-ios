import SwiftUI

struct SignalCard: View {
    let type: MomensSignalTagType
    let title: String
    let impact: String
    let sources: [MomensSourceType]
    let evidenceCount: Int
    let relativeTime: String
    let onTap: () -> Void

    private var sourceSummary: String {
        (sources.map(\.displayName) + ["근거 \(evidenceCount)"]).joined(separator: " · ")
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    MomensSignalTag(type: type)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .momensFont(.bodyB14)
                            .foregroundStyle(MomensColor.black)
                            .lineLimit(2)
                            .fixedSize(
                                horizontal: false, vertical: true
                            )

                        Text(impact)
                            .momensFont(.bodyM12)
                            .foregroundStyle(MomensColor.gray500)
                            .lineLimit(2)
                            .fixedSize(
                                horizontal: false, vertical: true
                            )
                    }
                }

                HStack(spacing: 0) {
                    Text(sourceSummary)
                        .lineLimit(1)

                    Spacer(minLength: 8)

                    Text(relativeTime)
                        .fixedSize(horizontal: true, vertical: false)
                }
                .momensFont(.captionM10)
                .foregroundStyle(MomensColor.gray300)
            }
            .padding(16)
            .background(
                MomensColor.white,
                in: .rect(cornerRadius: 8)
            )
            .contentShape(.rect(cornerRadius: 8))
        }
        // MOM-1166이 develop에 병합되면 MomensNoEffectButtonStyle로 교체해야 합니다.
        .buttonStyle(.plain)
    }
}

#Preview("SignalCard - 타입별") {
    ScrollView {
        VStack(spacing: 12) {
            ForEach(MomensSignalTagType.allCases, id: \.self) { type in
                SignalCard(
                    type: type,
                    title: "Android 13+ 권한 요청 플로우에서 이탈 가능성 발견",
                    impact: "MVP 완료율과 온보딩 품질에 영향을 줄 수 있습니다.",
                    sources: [.slack, .figma],
                    evidenceCount: 3,
                    relativeTime: "2시간 전",
                    onTap: {}
                )
            }
        }
        .padding(20)
        .frame(width: 320)
    }
    .background(MomensColor.uiBackground)
}

#Preview("SignalCard - 긴 문구 / 좁은 너비") {
    SignalCard(
        type: .risk,
        title: "권한 요청 플로우의 개선 방향과 사용자 이탈 가능성을 확인해 주세요.",
        impact: "MVP 완료율과 온보딩 품질에 영향을 줄 수 있습니다.",
        sources: [.slack, .figma],
        evidenceCount: 3,
        relativeTime: "2시간 전",
        onTap: {}
    )
    .frame(width: 280)
    .padding(20)
    .background(MomensColor.uiBackground)
}
