import SwiftUI

struct TaskAssigneeFilterSheet: View {
    let query: String
    let searchResults: [TaskFilterAssigneeUiModel]
    let selection: TaskAssigneeSelection
    let currentUser: TaskFilterAssigneeUiModel?
    let isSearching: Bool
    var searchFocus: FocusState<Bool>.Binding?
    let onQueryChange: (String) -> Void
    let onSearch: () -> Void
    let onAssigneeSelect: (TaskFilterAssigneeUiModel) -> Void
    let onAssigneeRemove: (TaskFilterAssigneeUiModel) -> Void
    let onUnassignedTap: () -> Void
    let onReset: () -> Void
    let onApply: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    TaskBottomSheetHeader(title: "담당자 필터")

                    VStack(alignment: .leading, spacing: 20) {
                        searchControls

                        if isSearching {
                            VStack(alignment: .leading, spacing: 20) {
                                Text("검색 결과")
                                    .momensFont(.bodyB14)
                                    .foregroundStyle(MomensColor.gray700)
                                if searchResults.isEmpty {
                                    Text("검색 결과가 없습니다.")
                                        .momensFont(.bodyM14)
                                        .foregroundStyle(MomensColor.gray600)
                                } else {
                                    assigneeList(searchResults, showsDelete: false)
                                }
                            }
                        } else if !selection.assignees.isEmpty {
                            VStack(alignment: .leading, spacing: 20) {
                                Text("선택한 담당자")
                                    .momensFont(.bodyB14)
                                    .foregroundStyle(MomensColor.gray700)
                                assigneeList(selection.assignees, showsDelete: true)
                            }
                        }

                    }
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)

            if !isSearching {
                TaskBottomSheetActions(onReset: onReset, onApply: onApply)
                    .padding(.horizontal, 4)
            }
        }
    }

    private var searchControls: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 12) {
                Text("빠른 선택")
                    .momensFont(.bodyB14)
                    .foregroundStyle(MomensColor.gray700)

                HStack(spacing: 8) {
                    if let currentUser {
                        MomensButton(
                            text: "나",
                            action: { onAssigneeSelect(currentUser) },
                            isSelected: selection.assignees.contains { $0.id == currentUser.id }
                        )
                    }
                    MomensButton(text: "미지정", action: onUnassignedTap, isSelected: selection.includesUnassigned)
                }
            }

            MomensSearchInput(
                text: Binding(get: { query }, set: onQueryChange),
                placeholder: "담당자 선택",
                focus: searchFocus,
                onSearch: onSearch
            )
        }
    }

    private func assigneeList(_ values: [TaskFilterAssigneeUiModel], showsDelete: Bool) -> some View {
        VStack(spacing: 8) {
            ForEach(values) { assignee in
                let isSelected = selection.assignees.contains { $0.id == assignee.id }
                MomensPeopleListItem(
                    text: assignee.name + (assignee.id == currentUser?.id ? " (나)" : ""),
                    profileImageUrl: assignee.profileImageUrl,
                    isSelected: isSelected,
                    onDeleteClick: showsDelete ? { onAssigneeRemove(assignee) } : nil,
                    onSelectClick: !showsDelete && !isSelected ? { onAssigneeSelect(assignee) } : nil,
                    onClick: {
                        if !showsDelete {
                            onAssigneeSelect(assignee)
                        }
                    }
                )
            }
        }
    }
}

#Preview("TaskAssigneeFilterSheet") {
    TaskAssigneeFilterSheet(
        query: "",
        searchResults: [],
        selection: .init(assignees: [
            TaskFilterAssigneeUiModel(id: "1", name: "김지윤"),
            TaskFilterAssigneeUiModel(id: "2", name: "강채원")
        ]),
        currentUser: TaskFilterAssigneeUiModel(id: "1", name: "김지윤"),
        isSearching: false,
        onQueryChange: { _ in },
        onSearch: {},
        onAssigneeSelect: { _ in },
        onAssigneeRemove: { _ in },
        onUnassignedTap: {},
        onReset: {},
        onApply: {}
    )
    .padding(16)
}
