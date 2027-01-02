struct TaskFilterAssigneeUiModel: Identifiable, Equatable {
    let id: String
    let name: String
    let profileImageUrl: String?

    init(id: String, name: String, profileImageUrl: String? = nil) {
        self.id = id
        self.name = name
        self.profileImageUrl = profileImageUrl
    }
}
