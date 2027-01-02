nonisolated enum APIError: Error {
    case invalidURL
    case unauthorized(ServerErrorBody? = nil)
    case server(statusCode: Int, error: ServerErrorBody? = nil)
    case decoding(Error)
    case network(Error)
}
