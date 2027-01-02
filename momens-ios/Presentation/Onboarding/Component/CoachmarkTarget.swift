import SwiftUI

struct CoachmarkTargetKey: PreferenceKey {
    static let defaultValue: [OnboardingCoachmarkStep: Anchor<CGRect>] = [:]

    static func reduce(
        value: inout [OnboardingCoachmarkStep: Anchor<CGRect>],
        nextValue: () -> [OnboardingCoachmarkStep: Anchor<CGRect>]
    ) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

extension View {
    func coachmarkTarget(_ step: OnboardingCoachmarkStep?) -> some View {
        anchorPreference(key: CoachmarkTargetKey.self, value: .bounds) { anchor in
            step.map { [$0: anchor] } ?? [:]
        }
    }
}
