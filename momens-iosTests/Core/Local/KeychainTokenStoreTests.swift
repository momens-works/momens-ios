import XCTest
@testable import momens_ios

nonisolated final class KeychainTokenStoreTests: XCTestCase {
    private var store: KeychainTokenStore!

    override func setUp() {
        super.setUp()
        store = KeychainTokenStore(service: "com.momens.tests.\(UUID().uuidString)")
    }

    override func tearDown() {
        store.clear()
        store = nil
        super.tearDown()
    }

    func test_저장하면_두_토큰을_함께_읽는다() throws {
        try store.save(accessToken: AccessToken("a"), refreshToken: RefreshToken("r"))

        XCTAssertEqual(store.accessToken, AccessToken("a"))
        XCTAssertEqual(store.refreshToken, RefreshToken("r"))
    }

    func test_다시_저장하면_두_토큰이_함께_교체된다() throws {
        try store.save(accessToken: AccessToken("a"), refreshToken: RefreshToken("r"))
        try store.save(accessToken: AccessToken("new-a"), refreshToken: RefreshToken("new-r"))

        XCTAssertEqual(store.accessToken, AccessToken("new-a"))
        XCTAssertEqual(store.refreshToken, RefreshToken("new-r"))
    }

    func test_clear하면_두_토큰이_모두_사라진다() throws {
        try store.save(accessToken: AccessToken("a"), refreshToken: RefreshToken("r"))

        store.clear()

        XCTAssertNil(store.accessToken)
        XCTAssertNil(store.refreshToken)
    }
}

nonisolated final class FirstLaunchTokenCleanerTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suiteName: String!

    override func setUp() {
        super.setUp()
        suiteName = "FirstLaunchTokenCleanerTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        super.tearDown()
    }

    func test_첫_실행이면_남아있던_토큰을_지운다() {
        let store = FakeTokenStore(accessToken: AccessToken("a"), refreshToken: RefreshToken("r"))

        FirstLaunchTokenCleaner(userDefaults: defaults).clearStaleSessionIfNeeded(in: store)

        XCTAssertNil(store.accessToken)
        XCTAssertNil(store.refreshToken)
    }

    func test_첫_실행이_아니면_토큰을_유지한다() {
        let cleaner = FirstLaunchTokenCleaner(userDefaults: defaults)
        cleaner.clearStaleSessionIfNeeded(in: FakeTokenStore())
        let store = FakeTokenStore(accessToken: AccessToken("a"), refreshToken: RefreshToken("r"))

        cleaner.clearStaleSessionIfNeeded(in: store)

        XCTAssertEqual(store.accessToken, AccessToken("a"))
        XCTAssertEqual(store.refreshToken, RefreshToken("r"))
    }
}
