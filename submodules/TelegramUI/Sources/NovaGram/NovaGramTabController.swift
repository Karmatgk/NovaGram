import UIKit
import AsyncDisplayKit
import Display

/// Hosts the UIKit dashboard inside Telegram's Display-based tab controller.
public final class NovaGramTabController: ViewController {
    private let dashboardController = NovaGramDashboardViewController()

    public init() {
        super.init(navigationBarPresentationData: nil)
        self.tabBarItem.title = "NovaGram"
        self.tabBarItem.image = UIImage(systemName: "sparkles")
        self.tabBarItem.accessibilityLabel = "NovaGram"
    }

    required public init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func loadDisplayNode() {
        self.displayNode = ASDisplayNode(viewBlock: {
            let view = UIView()
            view.backgroundColor = .systemBackground
            return view
        })
        self.displayNodeDidLoad()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        self.addChild(self.dashboardController)
        let dashboardView = self.dashboardController.view!
        dashboardView.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(dashboardView)
        NSLayoutConstraint.activate([
            dashboardView.topAnchor.constraint(equalTo: self.view.topAnchor),
            dashboardView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            dashboardView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            dashboardView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor)
        ])
        self.dashboardController.didMove(toParent: self)
    }
}
