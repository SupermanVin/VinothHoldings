import UIKit

protocol PortfolioHeaderViewDelegate: AnyObject {
    func portfolioHeader(_ header: PortfolioHeaderView, didSelectTab index: Int) // 0 = Positions, 1 = Holdings
    func portfolioHeaderDidTapSearch(_ header: PortfolioHeaderView)
    func portfolioHeaderDidTapSort(_ header: PortfolioHeaderView)
}

final class PortfolioHeaderView: UIView {

    weak var delegate: PortfolioHeaderViewDelegate?

    // MARK: - Background that paints under the status bar
    private let blueBG = UIView()

    // MARK: - Top bar (sits below safe area)
    private let topBar = UIView()
    private let profileIcon = UIImageView(image: UIImage(systemName: "person.circle"))
    private let titleLabel = UILabel()
    private let sortButton = UIButton(type: .system)
    private let searchButton = UIButton(type: .system)

    // MARK: - Tabs row
    private let tabsContainer = UIView()
    private let positionsButton = UIButton(type: .system)
    private let holdingsButton = UIButton(type: .system)
    private let underline = UIView()
    private var underlineLeading: NSLayoutConstraint!
    private var underlineWidth: NSLayoutConstraint!

    private let divider = UIView()

    // MARK: - State
    private(set) var selectedIndex: Int = 1 // default to HOLDINGS

    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        selectTab(index: selectedIndex, animated: false)
    }
    required init?(coder: NSCoder) { super.init(coder: coder)
        setupUI() }

    // MARK: - Public
    func selectTab(index: Int, animated: Bool) {
        selectedIndex = index
        let buttons = [positionsButton, holdingsButton]
        for (i, b) in buttons.enumerated() {
            b.setTitleColor(i == index ? .label : .secondaryLabel, for: .normal)
            b.titleLabel?.font = i == index
                ? .systemFont(ofSize: 14, weight: .semibold)
                : .systemFont(ofSize: 14, weight: .regular)
        }

        // move underline
        let target = index == 0 ? positionsButton : holdingsButton
        layoutIfNeeded()
        underlineWidth.constant = target.intrinsicContentSize.width
        underlineLeading.constant = target.frame.minX

        if animated {
            UIView.animate(withDuration: 0.22) { self.layoutIfNeeded() }
        } else {
            self.layoutIfNeeded()
        }

        delegate?.portfolioHeader(self, didSelectTab: index)
    }

    // MARK: - Actions
    @objc private func onPositions() { selectTab(index: 0, animated: true) }
    @objc private func onHoldings()  { selectTab(index: 1, animated: true) }
    @objc private func onSearch()    { delegate?.portfolioHeaderDidTapSearch(self) }
    @objc private func onSort()      { delegate?.portfolioHeaderDidTapSort(self) }

    // MARK: - UI
    private func setupUI() {
        backgroundColor = .systemBackground

        // 1) Blue background that extends ABOVE the safe area (under status bar)
        blueBG.translatesAutoresizingMaskIntoConstraints = false
        blueBG.backgroundColor = UIColor { trait in
            // darkened navy in dark mode, brighter in light mode
            trait.userInterfaceStyle == .dark
            ? UIColor(red: 16/255, green: 46/255, blue: 78/255, alpha: 1)
            : UIColor(red: 16/255, green: 72/255, blue: 118/255, alpha: 1)
        }
        addSubview(blueBG)

        // 2) Top bar content (kept inside safe area)
        topBar.translatesAutoresizingMaskIntoConstraints = false
        topBar.backgroundColor = .clear // color comes from blueBG behind it
        addSubview(topBar)

        profileIcon.translatesAutoresizingMaskIntoConstraints = false
        profileIcon.contentMode = .scaleAspectFit
        profileIcon.tintColor = .white

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Portfolio"
        titleLabel.textColor = .white
        titleLabel.font = .systemFont(ofSize: 22, weight: .semibold)

        sortButton.translatesAutoresizingMaskIntoConstraints = false
        sortButton.setImage(UIImage(systemName: "arrow.up.arrow.down"), for: .normal)
        sortButton.tintColor = .white
        sortButton.addTarget(self, action: #selector(onSort), for: .touchUpInside)

        searchButton.translatesAutoresizingMaskIntoConstraints = false
        searchButton.setImage(UIImage(systemName: "magnifyingglass"), for: .normal)
        searchButton.tintColor = .white
        searchButton.addTarget(self, action: #selector(onSearch), for: .touchUpInside)

        let rightStack = UIStackView(arrangedSubviews: [sortButton, verticalSeparator(), searchButton])
        rightStack.axis = .horizontal
        rightStack.spacing = 16
        rightStack.translatesAutoresizingMaskIntoConstraints = false

        topBar.addSubview(profileIcon)
        topBar.addSubview(titleLabel)
        topBar.addSubview(rightStack)

        // 3) Tabs row (white background like mock)
        tabsContainer.translatesAutoresizingMaskIntoConstraints = false
        tabsContainer.backgroundColor = .systemBackground
        addSubview(tabsContainer)

        [positionsButton, holdingsButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            $0.setTitleColor(.secondaryLabel, for: .normal)
            $0.titleLabel?.font = .systemFont(ofSize: 14)
            if #available(iOS 15.0, *) {
                var config = UIButton.Configuration.plain()
                config.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16)
                $0.configuration = config
            } else {
                $0.contentEdgeInsets = UIEdgeInsets(top: 10, left: 16, bottom: 10, right: 16)
            }
        }
        positionsButton.setTitle("POSITIONS", for: .normal)
        holdingsButton.setTitle("HOLDINGS", for: .normal)
        positionsButton.addTarget(self, action: #selector(onPositions), for: .touchUpInside)
        holdingsButton.addTarget(self, action: #selector(onHoldings), for: .touchUpInside)

        tabsContainer.addSubview(positionsButton)
        tabsContainer.addSubview(holdingsButton)

        underline.translatesAutoresizingMaskIntoConstraints = false
        underline.backgroundColor = .label
        tabsContainer.addSubview(underline)

        // Divider under tabs
        divider.translatesAutoresizingMaskIntoConstraints = false
        divider.backgroundColor = .separator
        addSubview(divider)

        // MARK: Constraints

        // Blue background fills from very top down to bottom of the topBar
        NSLayoutConstraint.activate([
            blueBG.topAnchor.constraint(equalTo: topAnchor),
            blueBG.leadingAnchor.constraint(equalTo: leadingAnchor),
            blueBG.trailingAnchor.constraint(equalTo: trailingAnchor),
        ])

        // Top bar is positioned below the safe area (so content avoids the island)
        NSLayoutConstraint.activate([
            topBar.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor),
            topBar.leadingAnchor.constraint(equalTo: leadingAnchor),
            topBar.trailingAnchor.constraint(equalTo: trailingAnchor),
            topBar.heightAnchor.constraint(equalToConstant: 56),

            profileIcon.leadingAnchor.constraint(equalTo: topBar.leadingAnchor, constant: 16),
            profileIcon.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),
            profileIcon.widthAnchor.constraint(equalToConstant: 24),
            profileIcon.heightAnchor.constraint(equalToConstant: 24),

            titleLabel.leadingAnchor.constraint(equalTo: profileIcon.trailingAnchor, constant: 10),
            titleLabel.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),

            rightStack.trailingAnchor.constraint(equalTo: topBar.trailingAnchor, constant: -16),
            rightStack.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),
        ])

        // Blue extends exactly to bottom of topBar
        blueBG.bottomAnchor.constraint(equalTo: topBar.bottomAnchor).isActive = true

        // Tabs row
        NSLayoutConstraint.activate([
            tabsContainer.topAnchor.constraint(equalTo: topBar.bottomAnchor),
            tabsContainer.leadingAnchor.constraint(equalTo: leadingAnchor),
            tabsContainer.trailingAnchor.constraint(equalTo: trailingAnchor),
            tabsContainer.heightAnchor.constraint(equalToConstant: 46),

            positionsButton.leadingAnchor.constraint(equalTo: tabsContainer.leadingAnchor, constant: 16),
            positionsButton.centerYAnchor.constraint(equalTo: tabsContainer.centerYAnchor),

            holdingsButton.leadingAnchor.constraint(equalTo: positionsButton.trailingAnchor, constant: 24),
            holdingsButton.centerYAnchor.constraint(equalTo: tabsContainer.centerYAnchor),
        ])

        // Underline
        underlineLeading = underline.leadingAnchor.constraint(equalTo: positionsButton.leadingAnchor)
        underlineWidth   = underline.widthAnchor.constraint(equalToConstant: positionsButton.intrinsicContentSize.width)
        NSLayoutConstraint.activate([
            underline.bottomAnchor.constraint(equalTo: tabsContainer.bottomAnchor),
            underline.heightAnchor.constraint(equalToConstant: 2),
            underlineLeading, underlineWidth
        ])

        // Divider under tabs
        NSLayoutConstraint.activate([
            divider.topAnchor.constraint(equalTo: tabsContainer.bottomAnchor),
            divider.leadingAnchor.constraint(equalTo: leadingAnchor),
            divider.trailingAnchor.constraint(equalTo: trailingAnchor),
            divider.heightAnchor.constraint(equalToConstant: 1.0 / UIScreen.main.scale)
        ])
    }

    private func verticalSeparator() -> UIView {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.backgroundColor = UIColor.white.withAlphaComponent(0.35)
        NSLayoutConstraint.activate([
            v.widthAnchor.constraint(equalToConstant: 1),
            v.heightAnchor.constraint(equalToConstant: 20)
        ])
        return v
    }
}
