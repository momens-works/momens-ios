enum TaskRole: String, CaseIterable, Hashable {
    case projectManager = "PM"
    case design = "Design"
    case frontend = "Frontend"
    case backend = "Backend"

    var title: String { rawValue }
}
