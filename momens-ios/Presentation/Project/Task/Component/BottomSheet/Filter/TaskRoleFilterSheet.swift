import SwiftUI

struct TaskRoleFilterSheet: View {
    let roles: [TaskRole]
    let selectedRoles: [TaskRole]
    let highlightedRoles: Set<TaskRole>
    let onRoleSelect: (TaskRole) -> Void
    let onRoleRemove: (TaskRole) -> Void
    let onReset: () -> Void
    let onApply: () -> Void

    private var availableRoles: [TaskRole] {
        roles.filter { !selectedRoles.contains($0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            ViewThatFits(in: .vertical) {
                sheetContent

                ScrollView {
                    sheetContent
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollDismissesKeyboard(.interactively)
            }

            TaskBottomSheetActions(
                onReset: onReset,
                onApply: onApply
            )
            .padding(.horizontal, 4)
        }
    }

    private var sheetContent: some View {
        VStack(alignment: .leading, spacing: 20) {
            TaskBottomSheetHeader(title: "역할 필터")

            VStack(alignment: .leading, spacing: 16) {
                if !selectedRoles.isEmpty {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("선택한 역할")
                            .momensFont(.bodyB14)
                            .foregroundStyle(MomensColor.gray700)
                        roleList(selectedRoles, isSelected: true)
                    }
                }
                VStack(alignment: .leading, spacing: 20) {
                    Text("전체")
                        .momensFont(.bodyB14)
                        .foregroundStyle(MomensColor.gray700)
                    roleList(availableRoles, isSelected: false)
                }
            }
        }
    }

    private func roleList(_ values: [TaskRole], isSelected: Bool) -> some View {
        VStack(spacing: 8) {
            ForEach(values, id: \.self) { role in
                let isHighlighted = !isSelected && highlightedRoles.contains(role)
                MomensPeopleListItem(
                    text: role.title,
                    isSelected: isSelected,
                    isHighlighted: isHighlighted,
                    showsProfile: false,
                    onDeleteClick: isSelected ? { onRoleRemove(role) } : nil,
                    onSelectClick: isHighlighted ? { onRoleSelect(role) } : nil,
                    onClick: {
                        if isSelected {
                            onRoleRemove(role)
                        } else {
                            onRoleSelect(role)
                        }
                    }
                )
            }
        }
    }

}

#Preview("TaskRoleFilterSheet") {
    @Previewable @State var selectedRoles: [TaskRole] = []
    @Previewable @State var highlightedRoles: Set<TaskRole> = []

    TaskRoleFilterSheet(
        roles: TaskRole.allCases,
        selectedRoles: selectedRoles,
        highlightedRoles: highlightedRoles,
        onRoleSelect: { role in
            highlightedRoles.remove(role)
            if !selectedRoles.contains(role) {
                selectedRoles.append(role)
            }
        },
        onRoleRemove: { role in
            selectedRoles.removeAll { $0 == role }
            highlightedRoles.insert(role)
        },
        onReset: {
            selectedRoles = []
            highlightedRoles.removeAll()
        },
        onApply: { highlightedRoles.removeAll() }
    )
    .padding(16)
}
