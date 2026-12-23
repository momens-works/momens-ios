import SwiftUI

/// SwiftUI의 `isPresented`와 UIKit의 모달 표시 상태를 맞춥니다.
struct MomensBottomSheetPresenter: UIViewControllerRepresentable {
    @Binding var isPresented: Bool
    let sheet: AnyView?

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIViewController(context: Context) -> AnchorViewController {
        let anchor = AnchorViewController()
        anchor.onAppear = { [weak coordinator = context.coordinator] in
            coordinator?.sync()
        }
        context.coordinator.anchor = anchor
        return anchor
    }

    func updateUIViewController(_ anchor: AnchorViewController, context: Context) {
        context.coordinator.isPresented = $isPresented
        context.coordinator.content = sheet
        context.coordinator.sync()
    }

    static func dismantleUIViewController(_ anchor: AnchorViewController, coordinator: Coordinator) {
        coordinator.sheetController?.onDismiss = nil
        coordinator.sheetController?.presentingViewController?.dismiss(animated: false)
    }

    @MainActor
    final class Coordinator {
        weak var anchor: UIViewController?
        var isPresented: Binding<Bool> = .constant(false)
        var content: AnyView?
        private(set) var sheetController: MomensBottomSheetController?
        private var isDismissingFromBinding = false

        func sync() {
            if let sheetController {
                if let content {
                    sheetController.update(content)
                }
                // 전환 중이면 전환이 끝난 뒤 다시 맞춥니다.
                guard !sheetController.isBeingPresented, !sheetController.isBeingDismissed else { return }
                if !isPresented.wrappedValue {
                    isDismissingFromBinding = true
                    sheetController.presentingViewController?.dismiss(animated: true)
                }
            } else if isPresented.wrappedValue, let content, let anchor, anchor.view.window != nil {
                present(content, from: anchor)
            }
        }

        private func present(_ content: AnyView, from anchor: UIViewController) {
            let controller = MomensBottomSheetController(content: content)
            controller.onDismiss = { [weak self] in
                guard let self else { return }
                sheetController = nil
                if isDismissingFromBinding {
                    // 닫히는 동안 다시 열라는 요청이 왔을 수 있습니다.
                    isDismissingFromBinding = false
                    sync()
                } else {
                    isPresented.wrappedValue = false
                }
            }
            sheetController = controller
            anchor.present(controller, animated: true) { [weak self] in
                self?.sync()
            }
        }
    }

    /// 화면에 붙기 전에는 모달을 띄울 수 없으므로, 나타난 시점을 알려줍니다.
    final class AnchorViewController: UIViewController {
        var onAppear: (() -> Void)?

        override func viewDidLoad() {
            super.viewDidLoad()
            view.isUserInteractionEnabled = false
        }

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            onAppear?()
        }
    }
}

/// 시트 모양과 콘텐츠를 담당합니다. 위치와 딤은 `MomensBottomSheetPresentationController`가 맡습니다.
final class MomensBottomSheetController: UIViewController {
    var onDismiss: (() -> Void)?

    private let host: UIHostingController<AnyView>
    private var bottomConstraint: NSLayoutConstraint?
    private var leadingConstraint: NSLayoutConstraint?
    private var trailingConstraint: NSLayoutConstraint?

    init(content: AnyView) {
        host = UIHostingController(rootView: AnyView(EmptyView()))
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .custom
        transitioningDelegate = self
        update(content)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(MomensColor.white)
        view.layer.cornerRadius = 20
        view.layer.cornerCurve = .continuous
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        view.clipsToBounds = true
        view.accessibilityViewIsModal = true

        // 시트가 움직이는 동안 safe area가 바뀌지 않도록 여백은 프레젠테이션 컨트롤러가 정합니다.
        host.safeAreaRegions = []
        host.view.backgroundColor = .clear
        host.view.translatesAutoresizingMaskIntoConstraints = false
        addChild(host)
        view.addSubview(host.view)
        host.didMove(toParent: self)

        let leading = host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor)
        let trailing = view.trailingAnchor.constraint(equalTo: host.view.trailingAnchor)
        let bottom = view.bottomAnchor.constraint(equalTo: host.view.bottomAnchor)
        // 닫힌 위치에서 높이가 잠시 0이 되어도 제약이 충돌하지 않게 합니다.
        bottom.priority = .defaultHigh
        NSLayoutConstraint.activate([
            host.view.topAnchor.constraint(equalTo: view.topAnchor), leading, trailing, bottom
        ])
        (leadingConstraint, trailingConstraint, bottomConstraint) = (leading, trailing, bottom)
    }

    override func accessibilityPerformEscape() -> Bool {
        dismiss(animated: true)
        return true
    }

    func update(_ content: AnyView) {
        host.rootView = AnyView(
            content.environment(\.bottomSheetHeightDidChange) { [weak self] in
                self?.sheetPresentation?.contentHeightDidChange()
            }
        )
    }

    func setContentInsets(_ insets: UIEdgeInsets) {
        loadViewIfNeeded()
        leadingConstraint?.constant = insets.left
        trailingConstraint?.constant = insets.right
        bottomConstraint?.constant = insets.bottom
    }

    func contentHeight(fitting size: CGSize) -> CGFloat {
        host.sizeThatFits(in: size).height.rounded(.up)
    }

    private var sheetPresentation: MomensBottomSheetPresentationController? {
        presentationController as? MomensBottomSheetPresentationController
    }
}

extension MomensBottomSheetController: UIViewControllerTransitioningDelegate {
    func presentationController(
        forPresented presented: UIViewController,
        presenting: UIViewController?,
        source: UIViewController
    ) -> UIPresentationController? {
        MomensBottomSheetPresentationController(presentedViewController: presented, presenting: presenting)
    }

    func animationController(
        forPresented presented: UIViewController,
        presenting: UIViewController,
        source: UIViewController
    ) -> UIViewControllerAnimatedTransitioning? {
        MomensBottomSheetAnimator(isPresenting: true)
    }

    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        MomensBottomSheetAnimator(isPresenting: false, velocity: sheetPresentation?.dismissVelocity ?? 0)
    }
}
