import SwiftUI

struct TaskDetailSummarySection: View {
    let title: String
    let status: MomensStatusEditType
    let roles: [String]
    let assigneeName: String?
    let priority: String
    let dueDate: Date?

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {

            TaskDetailTitleSection(title: title, status: status)

            TaskDetailInfoSection(
                roles: roles,
                assigneeName: assigneeName,
                priority: priority,
                dueDate: dueDate
            )

        }
    }
}

private struct TaskDetailTitleSection: View {
    let title: String
    let status: MomensStatusEditType

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            Text(title.isEmpty ? "새 태스크" : title)
                .momensFont(.titleB20)
                .foregroundStyle(MomensColor.black)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            MomensTaskTag(type: status)
                .fixedSize()
        }
    }
}

private struct TaskDetailInfoSection: View {
    let roles: [String]
    let assigneeName: String?
    let priority: String
    let dueDate: Date?

    private var displayRoles: [String] { roles.isEmpty ? ["미지정"] : roles }

    var body: some View {
        Grid(alignment: .topLeading, horizontalSpacing: 30, verticalSpacing: 10) {
            infoRow("역할") {
                HStack(spacing: 6) {
                    ForEach(displayRoles, id: \.self) { role in
                        MomensLabel(
                            text: role,
                            style: .detail
                        )
                    }
                }
            }

            infoRow("담당") { Text(assigneeName ?? "미지정") }
            infoRow("우선순위") { Text(priority) }
            infoRow("마감일") { Text(dueDate?.formattedKoreanDateWithWeekday() ?? "미지정") }
        }
        .momensFont(.bodyM12)
        .foregroundStyle(MomensColor.gray600)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .background(MomensColor.gray100, in: .rect(cornerRadius: 8))

    }

    private func infoRow<Content: View>(
        _ label: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        GridRow(alignment: .top) {
            Text(label)
                .momensFont(.bodyB12)
                .foregroundStyle(MomensColor.gray800)
                .gridColumnAlignment(.leading)

            content()
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

}

#Preview("Task Detail Summary") {
    TaskDetailSummarySection(
        title: "프로젝트 회의 준비",
        status: .todo,
        roles: ["PM"],
        assigneeName: "혜민",
        priority: "중간",
        dueDate: Date.now
    )
    .padding(20)
}

#Preview("Task Detail Summary - 70 Characters") {
    TaskDetailSummarySection(
        title: String(repeating: "일이삼사오육칠팔구십", count: 7),
        status: .todo,
        roles: ["PM"],
        assigneeName: "혜민",
        priority: "중간",
        dueDate: Date.now
    )
    .padding(20)
    .frame(width: 375)
}
