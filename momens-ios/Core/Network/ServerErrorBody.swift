nonisolated struct ServerErrorBody: Decodable, Equatable, Sendable {
    let code: String
    let message: String
}

nonisolated struct ServerErrorEnvelope: Decodable, Sendable {
    let error: ServerErrorBody
}
