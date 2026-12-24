import SwiftUI
import UIKit

struct TaskEditCompletionRuleInput: UIViewRepresentable {
    @Binding var text: String
    @Binding var isFocused: Bool

    static let maximumCount = 50

    private static var textAttributes: [NSAttributedString.Key: Any] {
        let typography = MomensTypography.bodyM12
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = typography.uiLineHeight - typography.uiFont.lineHeight
        return [
            .font: typography.uiFont,
            .foregroundColor: UIColor(MomensColor.gray800),
            .kern: typography.tracking,
            .paragraphStyle: paragraph
        ]
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> UITextView {
        let view = UITextView()
        let typography = MomensTypography.bodyM12
        view.backgroundColor = .clear
        view.tintColor = UIColor(MomensColor.gray800)
        view.isScrollEnabled = false
        view.textContainerInset = .zero
        view.textContainer.lineFragmentPadding = 0
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        context.coordinator.updateText(text, in: view)
        view.delegate = context.coordinator

        let placeholder = context.coordinator.placeholder
        placeholder.text = "완료기준을 입력해주세요."
        placeholder.font = typography.uiFont
        placeholder.textColor = UIColor(MomensColor.gray300)
        placeholder.isUserInteractionEnabled = false
        placeholder.isHidden = !text.isEmpty
        placeholder.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(placeholder)
        NSLayoutConstraint.activate([
            placeholder.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            placeholder.topAnchor.constraint(equalTo: view.topAnchor)
        ])
        return view
    }

    func updateUIView(_ view: UITextView, context: Context) {
        let coordinator = context.coordinator
        coordinator.parent = self
        if view.markedTextRange == nil, view.text != text {
            coordinator.isSynchronizing = true
            coordinator.updateText(text, in: view)
            coordinator.accept(view)
            coordinator.isSynchronizing = false
        }
        coordinator.placeholder.isHidden = !view.text.isEmpty
        if view.isFirstResponder != isFocused {
            DispatchQueue.main.async {
                if coordinator.parent.isFocused {
                    view.becomeFirstResponder()
                } else {
                    view.resignFirstResponder()
                }
            }
        }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextView, context: Context) -> CGSize? {
        guard let width = proposal.width else { return nil }
        let size = uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
        return CGSize(width: width, height: max(MomensTypography.bodyM12.uiLineHeight, size.height))
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        var parent: TaskEditCompletionRuleInput
        let placeholder = UILabel()
        var isSynchronizing = false
        private var acceptedText: String
        private var acceptedSelection = NSRange(location: 0, length: 0)

        init(parent: TaskEditCompletionRuleInput) {
            self.parent = parent
            acceptedText = parent.text
        }

        func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText: String) -> Bool {
            // Allow the IME to finish composing before validating its result.
            guard textView.markedTextRange == nil else { return true }
            guard let range = Range(range, in: textView.text) else { return false }
            let candidate = textView.text.replacingCharacters(in: range, with: replacementText)
            if candidate.count <= TaskEditCompletionRuleInput.maximumCount {
                acceptedSelection = textView.selectedRange
                return true
            }
            return false
        }

        func textViewDidChange(_ textView: UITextView) {
            synchronize(textView)
        }

        func textViewDidChangeSelection(_ textView: UITextView) {
            synchronize(textView)
        }

        func textViewDidBeginEditing(_ textView: UITextView) {
            parent.isFocused = true
        }

        func textViewDidEndEditing(_ textView: UITextView) {
            synchronize(textView)
            parent.isFocused = false
        }

        private func synchronize(_ view: UITextView) {
            guard !isSynchronizing else { return }
            placeholder.isHidden = !view.text.isEmpty
            view.invalidateIntrinsicContentSize()
            guard view.markedTextRange == nil else { return }
            if view.text.count > TaskEditCompletionRuleInput.maximumCount {
                // Reject an over-limit commit; preserve the original text and cursor.
                isSynchronizing = true
                updateText(acceptedText, in: view)
                view.selectedRange = acceptedSelection
                placeholder.isHidden = !acceptedText.isEmpty
                isSynchronizing = false
                return
            }
            accept(view)
            if parent.text != view.text {
                parent.text = view.text
            }
        }

        func accept(_ view: UITextView) {
            acceptedText = view.text
            acceptedSelection = view.selectedRange
        }

        func updateText(_ text: String, in view: UITextView) {
            let attributes = TaskEditCompletionRuleInput.textAttributes
            view.attributedText = NSAttributedString(string: text, attributes: attributes)
            view.typingAttributes = attributes
        }
    }
}

#Preview("Completion Input - Empty") {
    @Previewable @State var text = ""
    @Previewable @State var isFocused = false

    TaskEditCompletionRuleInput(text: $text, isFocused: $isFocused)
        .frame(width: 280)
        .padding(20)
}

#Preview("Completion Input - 50 Character Limit") {
    @Previewable @State var text = String(repeating: "완료 기준 ", count: 8) + "확인"
    @Previewable @State var isFocused = false

    VStack(alignment: .leading, spacing: 12) {
        TaskEditCompletionRuleInput(text: $text, isFocused: $isFocused)

        Text("\(text.count)/\(TaskEditCompletionRuleInput.maximumCount)")
            .momensFont(.bodyM12)
            .foregroundStyle(MomensColor.gray300)
    }
    .frame(width: 280)
    .padding(20)
}
