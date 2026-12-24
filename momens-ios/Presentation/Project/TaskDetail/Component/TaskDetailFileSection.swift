import SwiftUI

struct TaskDetailFileSection: View {
    let files: [TaskDetailFileUiModel]
    let onFileTap: (TaskDetailFileUiModel) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            MomensSectionTitle("관련자료", style: .bold)

            if files.isEmpty {
                Text("관련자료가 등록되지 않았습니다.")
                    .momensFont(.bodyM12)
                    .foregroundStyle(MomensColor.gray300)
            } else {
                VStack(spacing: 10) {
                    ForEach(files) { file in
                        TaskDetailFileListItem(
                            title: file.title,
                            role: file.role,
                            category: file.category,
                            type: file.type,
                            onTap: { onFileTap(file) }
                        )
                    }
                }
            }
        }
    }
}

#Preview("Files - Empty and Multiple") {
    VStack(alignment: .leading, spacing: 24) {
        TaskDetailFileSection(files: [], onFileTap: { _ in })

        TaskDetailFileSection(
            files: [
                .init(
                    id: "1",
                    title: "회원가입 에러 메시지 정책 초안",
                    role: "PM",
                    category: "copy policy",
                    type: .file
                ),
                .init(
                    id: "2",
                    title: "회원가입 에러 메시지 정책 초안과 온보딩 화면 디자인 검토 자료",
                    role: "Design",
                    category: "2026.07.15 22:48",
                    type: .figma
                ),
                .init(
                    id: "3",
                    title: "회원가입 유효성 검사 구현",
                    role: "iOS",
                    category: "Pull Request",
                    type: .github
                )
            ],
            onFileTap: { _ in }
        )
    }
    .padding(20)
}
