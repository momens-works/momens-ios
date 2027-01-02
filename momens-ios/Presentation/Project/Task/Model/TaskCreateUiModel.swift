import Foundation

struct TaskCreateUiModel: Equatable {
    static let maximumTitleCount = 70

    var title = ""
    var roles: [TaskRole] = []
    var priority: MomensImportantStatusLevel?
    var dueDate: TaskCreateDueDate = .notSelected

    var canCreate: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && title.count <= Self.maximumTitleCount
            && !roles.isEmpty
            && priority != nil
    }
}
