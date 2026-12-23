import UIKit

/// 시트를 화면 좌우와 하단에 붙여 배치하고, 딤과 드래그 닫기를 처리합니다.
final class MomensBottomSheetPresentationController: UIPresentationController {
    private(set) var dismissVelocity: CGFloat = 0

    private let dimmingView = UIView()
    private var dragOffset: CGFloat = 0
    private var keyboardFrame: CGRect = .null
    private var isTransitioning = false

    private var sheetController: MomensBottomSheetController? {
        presentedViewController as? MomensBottomSheetController
    }

    // MARK: Layout

    override var frameOfPresentedViewInContainerView: CGRect {
        guard let containerView, let sheetController else { return .zero }
        let bounds = containerView.bounds
        let insets = contentInsets(in: containerView)
        let maxHeight = bounds.height - containerView.safeAreaInsets.top
        let fitting = CGSize(
            width: bounds.width - insets.left - insets.right,
            height: max(0, maxHeight - insets.bottom)
        )
        let height = min(sheetController.contentHeight(fitting: fitting) + insets.bottom, maxHeight)
        return CGRect(x: 0, y: bounds.height - height, width: bounds.width, height: height)
    }

    override func containerViewWillLayoutSubviews() {
        super.containerViewWillLayoutSubviews()
        dimmingView.frame = containerView?.bounds ?? .zero
        if !isTransitioning {
            layoutSheet()
        }
    }

    func contentHeightDidChange() {
        guard !isTransitioning, let presentedView,
              frameOfPresentedViewInContainerView.height != presentedView.bounds.height else { return }
        UIView.animate(springDuration: 0.3, bounce: 0) {
            self.layoutSheet()
        }
    }

    private func layoutSheet() {
        guard let containerView, let presentedView else { return }
        sheetController?.setContentInsets(contentInsets(in: containerView))
        presentedView.frame = frameOfPresentedViewInContainerView.offsetBy(dx: 0, dy: dragOffset)
        presentedView.layoutIfNeeded()
        dimmingView.alpha = 1 - min(1, dragOffset / max(presentedView.bounds.height, 1))
    }

    /// 하단은 홈 인디케이터와 키보드 중 더 높은 쪽만큼 비웁니다.
    private func contentInsets(in containerView: UIView) -> UIEdgeInsets {
        var insets = containerView.safeAreaInsets
        if !keyboardFrame.isNull {
            let keyboard = containerView.convert(keyboardFrame, from: nil)
            insets.bottom = max(insets.bottom, containerView.bounds.maxY - keyboard.minY)
        }
        return insets
    }

    // MARK: Transition

    override func presentationTransitionWillBegin() {
        super.presentationTransitionWillBegin()
        guard let containerView, let presentedView else { return }
        isTransitioning = true

        dimmingView.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        dimmingView.frame = containerView.bounds
        dimmingView.alpha = 0
        dimmingView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleDimmingTap)))
        containerView.insertSubview(dimmingView, at: 0)

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan))
        pan.delegate = self
        presentedView.addGestureRecognizer(pan)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChangeFrame),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )

        sheetController?.setContentInsets(contentInsets(in: containerView))
        animateDimming(to: 1)
    }

    override func presentationTransitionDidEnd(_ completed: Bool) {
        super.presentationTransitionDidEnd(completed)
        isTransitioning = false
        if completed {
            containerView?.setNeedsLayout()
        } else {
            finishDismissal()
        }
    }

    override func dismissalTransitionWillBegin() {
        super.dismissalTransitionWillBegin()
        isTransitioning = true
        animateDimming(to: 0)
    }

    override func dismissalTransitionDidEnd(_ completed: Bool) {
        super.dismissalTransitionDidEnd(completed)
        isTransitioning = false
        if completed {
            finishDismissal()
        }
    }

    private func animateDimming(to alpha: CGFloat) {
        guard let coordinator = presentedViewController.transitionCoordinator else {
            dimmingView.alpha = alpha
            return
        }
        coordinator.animate { _ in self.dimmingView.alpha = alpha }
    }

    private func finishDismissal() {
        dimmingView.removeFromSuperview()
        sheetController?.onDismiss?()
    }

    // MARK: Interaction

    @objc private func handleDimmingTap() {
        presentedViewController.dismiss(animated: true)
    }

    @objc private func handlePan(_ pan: UIPanGestureRecognizer) {
        guard !isTransitioning, let containerView, let presentedView else { return }

        switch pan.state {
        case .changed:
            dragOffset = max(0, pan.translation(in: containerView).y)
            layoutSheet()
        case .ended, .cancelled, .failed:
            let velocity = pan.velocity(in: containerView).y
            if pan.state == .ended, shouldDismiss(velocity: velocity, height: presentedView.bounds.height) {
                dismissVelocity = velocity
                presentedViewController.dismiss(animated: true)
            } else {
                dragOffset = 0
                UIView.animate(springDuration: 0.3, bounce: 0) {
                    self.layoutSheet()
                }
            }
        default:
            break
        }
    }

    /// 손을 뗀 속도로 더 이동할 거리를 더해, 시트의 절반을 넘으면 닫습니다.
    private func shouldDismiss(velocity: CGFloat, height: CGFloat) -> Bool {
        let rate = UIScrollView.DecelerationRate.fast.rawValue
        let projected = dragOffset + velocity / 1000 * rate / (1 - rate)
        return projected > height / 2
    }

    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        guard let info = notification.userInfo,
              let frame = info[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        keyboardFrame = frame
        guard !isTransitioning else { return }
        let duration = info[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval ?? 0.25
        UIView.animate(withDuration: duration) {
            self.layoutSheet()
        }
    }
}

extension MomensBottomSheetPresentationController: UIGestureRecognizerDelegate {
    /// 아래로 끌 때만 시작하고, 스크롤이 맨 위가 아니면 스크롤에 양보합니다.
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let pan = gestureRecognizer as? UIPanGestureRecognizer, let view = pan.view else { return true }
        let velocity = pan.velocity(in: view)
        guard velocity.y > abs(velocity.x) else { return false }

        var touched = view.hitTest(pan.location(in: view), with: nil)
        while let current = touched, current !== view {
            if let scrollView = current as? UIScrollView,
               scrollView.contentOffset.y > -scrollView.adjustedContentInset.top {
                return false
            }
            touched = current.superview
        }
        return true
    }

    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldBeRequiredToFailBy other: UIGestureRecognizer
    ) -> Bool {
        other is UIPanGestureRecognizer && other.view is UIScrollView
    }
}

/// 시트 전체를 한 덩어리로 올리고 내립니다. 동작 줄이기가 켜져 있으면 페이드로 바꿉니다.
final class MomensBottomSheetAnimator: NSObject, UIViewControllerAnimatedTransitioning {
    private let isPresenting: Bool
    private let velocity: CGFloat

    init(isPresenting: Bool, velocity: CGFloat = 0) {
        self.isPresenting = isPresenting
        self.velocity = velocity
    }

    func transitionDuration(using context: UIViewControllerContextTransitioning?) -> TimeInterval {
        0.35
    }

    func animateTransition(using context: UIViewControllerContextTransitioning) {
        guard let controller = context.viewController(forKey: isPresenting ? .to : .from),
              let view = controller.view else {
            context.completeTransition(false)
            return
        }
        let container = context.containerView
        let reduceMotion = UIAccessibility.isReduceMotionEnabled

        if isPresenting {
            container.addSubview(view)
            view.frame = context.finalFrame(for: controller)
            view.layoutIfNeeded()
        }

        let shown = view.frame
        let hidden = reduceMotion ? shown : shown.offsetBy(dx: 0, dy: container.bounds.maxY - shown.minY)
        let distance = max(1, hidden.minY - shown.minY)
        if isPresenting {
            view.frame = hidden
            view.alpha = reduceMotion ? 0 : 1
        }

        UIView.animate(
            springDuration: transitionDuration(using: context),
            bounce: 0,
            initialSpringVelocity: velocity / distance
        ) {
            view.frame = self.isPresenting ? shown : hidden
            view.alpha = reduceMotion && !self.isPresenting ? 0 : 1
        } completion: { _ in
            let completed = !context.transitionWasCancelled
            if completed != self.isPresenting {
                view.removeFromSuperview()
            }
            context.completeTransition(completed)
        }
    }
}
