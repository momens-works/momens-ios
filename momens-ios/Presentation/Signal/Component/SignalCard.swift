import SwiftUI

struct SignalCard: View {
    let type: MomensSignalTagType
    let title: String
    let impact: String
    let onTap: () -> Void

    private func displayedText(_ text: String) -> String {
        let maximumCharacters = 40
        let normalizedText = text.split(whereSeparator: \.isNewline).joined(separator: " ")

        guard normalizedText.count > maximumCharacters else {
            return normalizedText
        }

        return String(normalizedText.prefix(maximumCharacters - 1)) + "…"
    }

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    MomensSignalTag(type: type, typography: .captionB10)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(displayedText(title))
                            .momensFont(.bodyB14)
                            .foregroundStyle(MomensColor.black)
                            .lineLimit(2)
                            .truncationMode(.tail)
                            .fixedSize(
                                horizontal: false, vertical: true
                            )

                        Text(displayedText(impact))
                            .momensFont(.bodyM12)
                            .foregroundStyle(MomensColor.gray500)
                            .lineLimit(2)
                            .truncationMode(.tail)
                            .fixedSize(
                                horizontal: false, vertical: true
                            )
                    }
                }

                Spacer(minLength: 0)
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
        title: String(
            repeating: "권한 요청 플로우의 개선 방향을 확인해 주세요. ",
            count: 4
        ),
        impact: String(
            repeating: "MVP 완료율과 온보딩 품질에 영향을 줄 수 있습니다. ",
            count: 4
        ),
        onTap: {}
    )
    .frame(width: 280)
    .padding(20)
    .background(MomensColor.uiBackground)
}

#Preview("SignalCard - 20 / 21 / 40 / 41자") {
    ScrollView {
        VStack(alignment: .leading, spacing: 12) {
            ForEach([20, 21, 40, 41], id: \.self) { count in
                Text("\(count)자")
                    .momensFont(.captionM11)
                    .foregroundStyle(MomensColor.gray500)

                SignalCard(
                    type: .risk,
                    title: String(repeating: "가", count: count),
                    impact: String(repeating: "나", count: count),
                    onTap: {}
                )
            }
        }
        .padding(20)
    }
    .frame(width: 320)
    .background(MomensColor.uiBackground)
}
