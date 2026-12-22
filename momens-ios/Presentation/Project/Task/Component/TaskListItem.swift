import SwiftUI

struct TaskListItem: View {
    let item: TaskListItemUiModel
    let onTap: (String) -> Void

    var body: some View {
        Button {
            onTap(item.id)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .center, spacing: 8) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(item.displayTitle)
                            .momensFont(.bodyB14)
                            .foregroundStyle(MomensColor.gray900)
                            .multilineTextAlignment(.leading)
                            .lineLimit(1)
                            .truncationMode(.tail)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        HStack(spacing: 6) {
                            if let displayRole = item.displayRole {
                                TaskListTag(text: displayRole.withAdditionalCount(item.roles.count))
                            }

                            TaskListTag(text: item.assignee ?? "미지정")
                        }
                    }

                    Image("ic_next")
                        .resizable()
                        .frame(width: 24, height: 24)
                }

                TaskListItemFooter(
                    dueDate: item.dueDate,
                    isOverdue: item.isOverdue,
                    priority: item.priority,
                    attachmentCount: item.attachmentCount
                )
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(MomensColor.white, in: RoundedRectangle(cornerRadius: 8))
            .momensShadow(MomensEffect.uiShadow)
        }
        .buttonStyle(MomensNoEffectButtonStyle())
    }
}

private struct TaskListTag: View {
    let text: String

    var body: some View {
        Text(text)
            .momensFont(.bodyM12)
            .foregroundStyle(MomensColor.gray700)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(MomensColor.gray100, in: .rect(cornerRadius: 4))
    }
}

private struct TaskListItemFooter: View {
    let dueDate: String?
    let isOverdue: Bool
    let priority: MomensImportantStatusLevel
    let attachmentCount: Int

    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 4) {
                Image("ic_calendar")
                    .resizable()
                    .frame(width: 18, height: 18)
                    .foregroundStyle(MomensColor.gray600)

                Text(dueDate ?? "-")
                    .momensFont(.bodyM12)
                    .foregroundStyle(dueDate != nil && isOverdue ? MomensColor.pointRed : MomensColor.gray600)
            }

            Spacer(minLength: 0)

            MomensImportantStatus(level: priority, style: .taskList)

            HStack(spacing: 2) {
                Image("ic_clip")
                    .resizable()
                    .frame(width: 18, height: 18)

                Text(attachmentCount.formatted())
                    .momensFont(.bodyM12)
            }
        }
        .foregroundStyle(MomensColor.gray600)
        .padding(.vertical, 4)
        .overlay(alignment: .top) {
            MomensColor.gray100.frame(height: 1)
        }
    }
}

#Preview("TaskListItem - 기본") {
    TaskListItem(
        item: TaskListItemUiModel(
            id: "task-1",
            title: "text",
            roles: ["Android"],
            assignee: "강채원",
            dueDate: "9/25",
            isOverdue: false,
            priority: .low,
            attachmentCount: 2
        ),
        onTap: { _ in }
    )
    .padding(16)
    .background(MomensColor.uiBackground)
}

#Preview("TaskListItem - 여러 역할") {
    TaskListItem(
        item: TaskListItemUiModel(
            id: "task-2",
            title: "권한 요청 플로우를 수정하고 관련 문서를 업데이트합니다",
            roles: ["Android", "iOS", "PM"],
            assignee: "혜민",
            dueDate: nil,
            isOverdue: false,
            priority: .high,
            attachmentCount: 0
        ),
        onTap: { _ in }
    )
    .padding(16)
    .background(MomensColor.uiBackground)
}
