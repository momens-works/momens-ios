//
//  AppCoordinatorTests.swift
//  momens-iosTests
//

@testable import momens_ios
import Observation
import SwiftUI
import UIKit
import XCTest

final class AppCoordinatorTests: XCTestCase {
    func testMoveToSignInUpdatesAppState() {
        let coordinator = AppCoordinator()

        coordinator.moveToSignIn()

        XCTAssertEqual(coordinator.state, .signIn)
    }

    func testMoveToOnboardingUpdatesAppState() {
        let coordinator = AppCoordinator()

        coordinator.moveToOnboarding()

        XCTAssertEqual(coordinator.state, .onboarding)
    }

    func testMoveToMainUpdatesAppState() {
        let coordinator = AppCoordinator()

        coordinator.moveToMain()

        XCTAssertEqual(coordinator.state, .main)
    }
}

// MARK: - Task sheet height regressions

@MainActor
final class TaskSheetLayoutTests: XCTestCase {
    func testEmptyAssigneeSheetUsesContentHeight() async {
        let sheet = makeAssigneeSheet(results: [], isSearching: false)
        let size = UIHostingController(rootView: sheet).sizeThatFits(in: CGSize(width: 360, height: 700))
        XCTAssertLessThan(size.height, 400)
    }

    func testRoleSheetDoesNotFillAvailableHeight() async {
        let sheet = TaskRoleFilterSheet(
            roles: TaskRole.allCases,
            selectedRoles: [],
            highlightedRoles: [],
            onRoleSelect: { _ in },
            onRoleRemove: { _ in },
            onReset: {},
            onApply: {}
        )
        let size = UIHostingController(rootView: sheet).sizeThatFits(in: CGSize(width: 360, height: 800))
        XCTAssertLessThan(size.height, 650)
    }

    func testLongSearchResultsFitInsideAvailableHeight() async {
        let people = (1...100).map { TaskFilterAssigneeUiModel(id: "\($0)", name: "구성원 \($0)") }
        let sheet = makeAssigneeSheet(results: people, isSearching: true)
        let size = UIHostingController(rootView: sheet).sizeThatFits(in: CGSize(width: 360, height: 500))
        XCTAssertLessThanOrEqual(size.height, 500)
        XCTAssertGreaterThan(size.height, 300)
    }

    func testCalendarSheetUsesContentHeight() async {
        let sheet = TaskDueDateFilterSheet(
            month: CalendarMonth(year: 2027, month: 1),
            selection: .empty,
            onMonthChange: { _ in },
            onSelectionChange: { _ in },
            onUnassigned: {},
            onApply: {}
        )
        let size = UIHostingController(rootView: sheet).sizeThatFits(in: CGSize(width: 360, height: 900))
        XCTAssertLessThan(size.height, 800)
    }

    private func makeAssigneeSheet(
        results: [TaskFilterAssigneeUiModel], isSearching: Bool
    ) -> TaskAssigneeFilterSheet {
        TaskAssigneeFilterSheet(
            query: "",
            searchResults: results,
            selection: .init(),
            currentUser: nil,
            isSearching: isSearching,
            onQueryChange: { _ in },
            onSearch: {},
            onAssigneeSelect: { _ in },
            onAssigneeRemove: { _ in },
            onUnassignedTap: {},
            onReset: {},
            onApply: {}
        )
    }
}

// MARK: - Completion rule input regressions

final class TaskEditCompletionRuleInputTests: XCTestCase {
    private final class State {
        var text: String
        var focused = false

        init(_ text: String) { self.text = text }
    }

    private struct Fixture {
        let state: State
        let coordinator: TaskEditCompletionRuleInput.Coordinator
        let view: UITextView
    }

    private func makeInput(_ text: String) -> Fixture {
        let state = State(text)
        let input = TaskEditCompletionRuleInput(
            text: Binding(get: { state.text }, set: { state.text = $0 }),
            isFocused: Binding(get: { state.focused }, set: { state.focused = $0 })
        )
        let view = UITextView()
        view.text = text
        view.selectedRange = NSRange(location: text.utf16.count, length: 0)
        let coordinator = TaskEditCompletionRuleInput.Coordinator(parent: input)
        coordinator.accept(view)
        return Fixture(state: state, coordinator: coordinator, view: view)
    }

    func testInsertionAtLimitPreservesExistingTail() {
        let original = String(repeating: "가", count: 49) + "끝"
        let fixture = makeInput(original)
        let state = fixture.state
        let coordinator = fixture.coordinator
        let view = fixture.view
        let allowed = coordinator.textView(view, shouldChangeTextIn: NSRange(location: 0, length: 0),
                                           replacementText: "새")
        XCTAssertFalse(allowed)
        XCTAssertEqual(state.text, original)
        XCTAssertEqual(view.text, original)
    }

    func testReplacingSelectionAtLimitIsAllowed() {
        let fixture = makeInput(String(repeating: "가", count: 50))
        let coordinator = fixture.coordinator
        let view = fixture.view
        XCTAssertTrue(coordinator.textView(view, shouldChangeTextIn: NSRange(location: 5, length: 1),
                                          replacementText: "나"))
    }

    func testSpacesAndLongPasteCountTowardLimit() {
        let fixture = makeInput(String(repeating: " ", count: 49))
        let coordinator = fixture.coordinator
        let view = fixture.view
        let range = NSRange(location: 49, length: 0)
        XCTAssertTrue(coordinator.textView(view, shouldChangeTextIn: range, replacementText: "가"))
        XCTAssertFalse(coordinator.textView(view, shouldChangeTextIn: range, replacementText: "가나"))
    }

    func testEmojiCountsAsOneCharacter() {
        let fixture = makeInput(String(repeating: "가", count: 49))
        let coordinator = fixture.coordinator
        let view = fixture.view
        XCTAssertTrue(coordinator.textView(view, shouldChangeTextIn: NSRange(location: 49, length: 0),
                                          replacementText: "👨‍👩‍👧‍👦"))
    }

    func testMarkedKoreanTextIsNotPublishedUntilCommitted() {
        let initial = String(repeating: "가", count: 49)
        let fixture = makeInput(initial)
        let state = fixture.state
        let coordinator = fixture.coordinator
        let view = fixture.view
        view.setMarkedText("ㅎ", selectedRange: NSRange(location: 1, length: 0))
        XCTAssertNotNil(view.markedTextRange)
        coordinator.textViewDidChange(view)
        XCTAssertEqual(state.text, initial)
        view.setMarkedText("한", selectedRange: NSRange(location: 1, length: 0))
        view.unmarkText()
        coordinator.textViewDidChange(view)
        XCTAssertEqual(state.text, initial + "한")
    }

    func testOverLimitCompositionRestoresOriginalAndSelection() {
        let initial = String(repeating: "가", count: 50)
        let fixture = makeInput(initial)
        let state = fixture.state
        let coordinator = fixture.coordinator
        let view = fixture.view
        view.selectedRange = NSRange(location: 0, length: 0)
        coordinator.textViewDidChangeSelection(view)
        view.setMarkedText("한", selectedRange: NSRange(location: 1, length: 0))
        coordinator.textViewDidChange(view)
        XCTAssertNotNil(view.markedTextRange)
        XCTAssertEqual(state.text, initial)
        view.unmarkText()
        coordinator.textViewDidChange(view)
        XCTAssertEqual(view.text, initial)
        XCTAssertEqual(state.text, initial)
        XCTAssertEqual(view.selectedRange, NSRange(location: 0, length: 0))
        assertCompletionRuleTypography(view)
    }
}

final class TaskEditCompletionRuleRenderingTests: XCTestCase {
    @Observable
    fileprivate final class State {
        var text: String
        var isChecked: Bool

        init(text: String, isChecked: Bool = false) {
            self.text = text
            self.isChecked = isChecked
        }
    }

    private struct Content: View {
        let state: State

        var body: some View {
            TaskEditCompletionRuleBox(
                text: Binding(get: { state.text }, set: { state.text = $0 }),
                isChecked: Binding(get: { state.isChecked }, set: { state.isChecked = $0 }),
                onDeleteTap: {},
                onDragStart: {},
                onDragChanged: { _ in },
                onDragEnded: {}
            )
        }
    }

    private struct Fixture {
        let window: UIWindow
        let host: UIHostingController<Content>
        let input: UITextView
    }

    private func makeBox(_ state: State) throws -> Fixture {
        let host = UIHostingController(rootView: Content(state: state))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 343, height: 200))
        window.rootViewController = host
        window.isHidden = false
        host.view.setNeedsLayout()
        host.view.layoutIfNeeded()
        let input = try XCTUnwrap(findTextView(in: host.view))
        addTeardownBlock {
            window.isHidden = true
            window.rootViewController = nil
        }
        return Fixture(window: window, host: host, input: input)
    }

    private func findTextView(in view: UIView) -> UITextView? {
        if let input = view as? UITextView { return input }
        return view.subviews.lazy.compactMap { self.findTextView(in: $0) }.first
    }

    private func waitUntil(_ condition: @escaping () -> Bool) {
        let expectation = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in condition() }, object: nil)
        wait(for: [expectation], timeout: 2)
    }

    func testInitialTextHasTypography() throws {
        let fixture = try makeBox(State(text: "첫 번째 줄\n두 번째 줄"))

        assertCompletionRuleTypography(fixture.input)
    }

    func testExternalTextUpdatePreservesTypography() throws {
        let state = State(text: "기존 기준")
        let fixture = try makeBox(state)

        state.text = "수정한 기준\n두 번째 줄"
        waitUntil { fixture.input.text == state.text }

        assertCompletionRuleTypography(fixture.input)
    }

    func testEmptyRulePreservesCheckedStateAfterInitialAndParentUpdates() throws {
        let state = State(text: " \n", isChecked: true)
        let fixture = try makeBox(state)
        XCTAssertTrue(state.isChecked)

        state.isChecked = false
        fixture.host.rootView = Content(state: state)
        fixture.host.view.layoutIfNeeded()
        XCTAssertFalse(state.isChecked)
        state.isChecked = true
        fixture.host.rootView = Content(state: state)
        fixture.host.view.layoutIfNeeded()
        XCTAssertTrue(state.isChecked)

        state.text = "완료 기준"
        waitUntil { fixture.input.text == state.text }
        XCTAssertTrue(state.isChecked)

        state.text = " \n"
        waitUntil { fixture.input.text == state.text }
        XCTAssertTrue(state.isChecked)
    }
}

private func assertCompletionRuleTypography(_ view: UITextView, file: StaticString = #filePath, line: UInt = #line) {
    let typography = MomensTypography.bodyM12
    let attributes = view.attributedText.attributes(at: 0, effectiveRange: nil)
    for attributes in [attributes, view.typingAttributes] {
        let paragraph = attributes[.paragraphStyle] as? NSParagraphStyle
        XCTAssertEqual(paragraph?.lineSpacing, typography.uiLineHeight - typography.uiFont.lineHeight,
                       file: file, line: line)
        XCTAssertEqual(paragraph?.minimumLineHeight, 0, file: file, line: line)
        XCTAssertEqual(paragraph?.maximumLineHeight, 0, file: file, line: line)
        XCTAssertEqual((attributes[.kern] as? NSNumber)?.doubleValue, Double(typography.tracking),
                       file: file, line: line)
        XCTAssertEqual(attributes[.font] as? UIFont, typography.uiFont, file: file, line: line)
    }
}
