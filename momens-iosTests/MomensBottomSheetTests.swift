import SwiftUI
import XCTest
@testable import momens_ios

@MainActor
final class MomensBottomSheetTests: XCTestCase {
    @Observable
    final class State {
        var isPresented = true
        var contentHeight: CGFloat = 200
    }

    private struct Screen: View {
        @Bindable var state: State

        var body: some View {
            Color.gray.momensBottomSheet(isPresented: $state.isPresented) {
                Color.orange.frame(height: state.contentHeight)
            } footer: {
                Color.blue.frame(height: 60)
            }
        }
    }

    private final class PanStub: UIPanGestureRecognizer {
        var stubState = UIGestureRecognizer.State.changed
        var stubTranslation = CGPoint.zero
        var stubVelocity = CGPoint.zero

        override var state: UIGestureRecognizer.State {
            get { stubState }
            set { stubState = newValue }
        }

        override func translation(in view: UIView?) -> CGPoint { stubTranslation }
        override func velocity(in view: UIView?) -> CGPoint { stubVelocity }
    }

    private let handleHeight: CGFloat = 35
    private let footerHeight: CGFloat = 60

    private func makeWindow(_ state: State) throws -> UIWindow {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: Screen(state: state))
        window.makeKeyAndVisible()
        addTeardownBlock { @MainActor in
            window.isHidden = true
            window.rootViewController = nil
        }
        return window
    }

    private func waitUntil(_ condition: @escaping () -> Bool) {
        let expectation = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in condition() }, object: nil)
        wait(for: [expectation], timeout: 5)
    }

    private func waitForSheet(in window: UIWindow) throws -> MomensBottomSheetController {
        waitUntil {
            guard let sheet = window.rootViewController?.presentedViewController else { return false }
            return !sheet.isBeingPresented
        }
        return try XCTUnwrap(window.rootViewController?.presentedViewController as? MomensBottomSheetController)
    }

    private func assertAttachedToEdges(_ sheet: UIViewController, in window: UIWindow, line: UInt = #line) {
        let frame = sheet.view.convert(sheet.view.bounds, to: window)
        XCTAssertEqual(frame.minX, 0, accuracy: 0.5, line: line)
        XCTAssertEqual(frame.maxX, window.bounds.maxX, accuracy: 0.5, line: line)
        XCTAssertEqual(frame.maxY, window.bounds.maxY, accuracy: 0.5, line: line)
    }

    func testSheetAttachesToEdgesAndFitsContent() throws {
        let window = try makeWindow(State())
        let sheet = try waitForSheet(in: window)

        assertAttachedToEdges(sheet, in: window)
        let expected = handleHeight + 200 + footerHeight + window.safeAreaInsets.bottom
        XCTAssertEqual(sheet.view.bounds.height, expected, accuracy: 1)
    }

    func testSheetFollowsContentHeightUpToSafeArea() throws {
        let state = State()
        let window = try makeWindow(state)
        let sheet = try waitForSheet(in: window)

        state.contentHeight = 400
        let expected = handleHeight + 400 + footerHeight + window.safeAreaInsets.bottom
        waitUntil { abs(sheet.view.bounds.height - expected) <= 1 }
        assertAttachedToEdges(sheet, in: window)

        state.contentHeight = 3000
        let maxHeight = window.bounds.height - window.safeAreaInsets.top
        waitUntil { abs(sheet.view.bounds.height - maxHeight) <= 1 }
        assertAttachedToEdges(sheet, in: window)
    }

    func testDragFollowsFingerAndFlickDismisses() throws {
        let state = State()
        let window = try makeWindow(state)
        let sheet = try waitForSheet(in: window)
        let presentation = try XCTUnwrap(sheet.presentationController)
        let handlePan = NSSelectorFromString("handlePan:")
        let restingY = sheet.view.frame.minY

        let pan = PanStub()
        pan.stubTranslation.y = 40
        presentation.perform(handlePan, with: pan)
        XCTAssertEqual(sheet.view.frame.minY, restingY + 40, accuracy: 0.5)

        pan.stubState = .ended
        presentation.perform(handlePan, with: pan)
        XCTAssertEqual(sheet.view.frame.minY, restingY, accuracy: 0.5)
        XCTAssertTrue(state.isPresented)

        pan.stubVelocity.y = 2000
        pan.stubState = .changed
        presentation.perform(handlePan, with: pan)
        pan.stubState = .ended
        presentation.perform(handlePan, with: pan)
        waitUntil { !state.isPresented && window.rootViewController?.presentedViewController == nil }
    }

    func testBindingDismissesSheet() throws {
        let state = State()
        let window = try makeWindow(state)
        _ = try waitForSheet(in: window)

        state.isPresented = false
        waitUntil { window.rootViewController?.presentedViewController == nil }
        XCTAssertFalse(state.isPresented)
    }
}
