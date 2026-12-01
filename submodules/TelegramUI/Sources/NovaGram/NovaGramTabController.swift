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
        self.displayNode = ASDisplayNode(viewBlock: { [weak self] in
            guard let self else { return UIView() }
            return self.dashboardController.view
        })
        self.displayNodeDidLoad()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        self.addChild(self.dashboardController)
        self.dashboardController.didMove(toParent: self)
    }
}
