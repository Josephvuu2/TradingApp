import UIKit

class ViewController: UIViewController {

    let store = TradeStore.shared

    let backgroundColor = UIColor(
        red: 13/255, green: 21/255, blue: 32/255, alpha: 1
    )

    let cardColor = UIColor(
        red: 28/255, green: 41/255, blue: 57/255, alpha: 1
    )

    let accentColor = UIColor(
        red: 34/255, green: 197/255, blue: 94/255, alpha: 1
    )

    let stack = UIStackView()

    override func loadView() {
        view = UIView()
        view.backgroundColor = backgroundColor
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .dark
        setupDashboard()
        refreshDashboard()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshDashboard()
    }

    func setupDashboard() {

        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)

        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        scrollView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor
            ),
            scrollView.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor
            ),
            scrollView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor
            ),
            scrollView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor
            ),
            stack.topAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.topAnchor,
                constant: 20
            ),
            stack.bottomAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.bottomAnchor,
                constant: -20
            ),
            stack.leadingAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.leadingAnchor,
                constant: 20
            ),
            stack.trailingAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.trailingAnchor,
                constant: -20
            ),
            stack.widthAnchor.constraint(
                equalTo: scrollView.frameLayoutGuide.widthAnchor,
                constant: -40
            )
        ])
    }

    func refreshDashboard() {

        for item in stack.arrangedSubviews {
            stack.removeArrangedSubview(item)
            item.removeFromSuperview()
        }

        let title = makeLabel(
            "TradingApp", size: 32, bold: true
        )

        stack.addArrangedSubview(title)

        let subtitle = makeLabel(
            "Trading Dashboard", size: 16
        )

        subtitle.textColor = .lightGray
        stack.addArrangedSubview(subtitle)

        stack.addArrangedSubview(
            makeCard(
                "Account Balance",
                money(store.accountBalance)
            )
        )

        let row1 = UIStackView()
        row1.axis = .horizontal
        row1.spacing = 12
        row1.distribution = .fillEqually

        row1.addArrangedSubview(
            makeCard(
                "Today's P/L",
                signedMoney(store.todaysProfitLoss),
                color: profitColor(store.todaysProfitLoss)
            )
        )

        row1.addArrangedSubview(
            makeCard(
                "Open Trades",
                "\(store.openTrades)"
            )
        )

        stack.addArrangedSubview(row1)

        let row2 = UIStackView()
        row2.axis = .horizontal
        row2.spacing = 12
        row2.distribution = .fillEqually

        row2.addArrangedSubview(
            makeCard(
                "Win Rate",
                String(format: "%.0f%%", store.winRate)
            )
        )

        row2.addArrangedSubview(
            makeCard(
                "Total Trades",
                "\(store.totalTrades)"
            )
        )

        stack.addArrangedSubview(row2)

        let addButton = makeButton("+ Add Trade")
        addButton.backgroundColor = accentColor
        addButton.setTitleColor(.black, for: .normal)

        addButton.addTarget(
            self,
            action: #selector(openAddTrade),
            for: .touchUpInside
        )

        stack.addArrangedSubview(addButton)

        let historyButton = makeButton(
            "View Trade History"
        )

        historyButton.backgroundColor = cardColor

        historyButton.addTarget(
            self,
            action: #selector(openTradeHistory),
            for: .touchUpInside
        )

        stack.addArrangedSubview(historyButton)

        stack.addArrangedSubview(
            makeLabel("Recent Trades", size: 20, bold: true)
        )

        if store.trades.isEmpty {

            let emptyLabel = makeLabel(
                "No trades recorded yet", size: 15
            )

            emptyLabel.textColor = .lightGray
            emptyLabel.textAlignment = .center

            stack.addArrangedSubview(emptyLabel)

        } else {

            for trade in store.trades.prefix(3) {

                let description = trade.isOpen
                    ? "Open"
                    : signedMoney(trade.profitLoss)

                let card = makeCard(
                    "\(trade.symbol) - \(trade.direction)",
                    description,
                    color: trade.isOpen
                        ? .systemOrange
                        : profitColor(trade.profitLoss)
                )

                stack.addArrangedSubview(card)
            }
        }
    }

    func money(_ amount: Double) -> String {

        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "en_US")

        return formatter.string(
            from: NSNumber(value: amount)
        ) ?? "$0.00"
    }

    func signedMoney(_ amount: Double) -> String {

        if amount > 0 {
            return "+" + money(amount)
        }

        return money(amount)
    }

    func profitColor(_ amount: Double) -> UIColor {

        if amount > 0 {
            return accentColor
        } else if amount < 0 {
            return .systemRed
        }

        return .white
    }

    func makeLabel(
        _ text: String,
        size: CGFloat,
        bold: Bool = false
    ) -> UILabel {

        let label = UILabel()
        label.text = text
        label.textColor = .white

        label.font = bold
            ? .boldSystemFont(ofSize: size)
            : .systemFont(ofSize: size)

        label.numberOfLines = 0

        return label
    }

    func makeCard(
        _ title: String,
        _ value: String,
        color: UIColor = .white
    ) -> UIView {

        let card = UIView()
        card.backgroundColor = cardColor
        card.layer.cornerRadius = 16

        let titleLabel = makeLabel(title, size: 14)
        titleLabel.textColor = .lightGray

        let valueLabel = makeLabel(
            value, size: 26, bold: true
        )

        valueLabel.textColor = color

        let cardStack = UIStackView(
            arrangedSubviews: [titleLabel, valueLabel]
        )

        cardStack.axis = .vertical
        cardStack.spacing = 8
        cardStack.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(cardStack)

        NSLayoutConstraint.activate([
            cardStack.topAnchor.constraint(
                equalTo: card.topAnchor, constant: 16
            ),
            cardStack.bottomAnchor.constraint(
                equalTo: card.bottomAnchor, constant: -16
            ),
            cardStack.leadingAnchor.constraint(
                equalTo: card.leadingAnchor, constant: 16
            ),
            cardStack.trailingAnchor.constraint(
                equalTo: card.trailingAnchor, constant: -16
            )
        ])

        return card
    }

    func makeButton(_ title: String) -> UIButton {

        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .boldSystemFont(ofSize: 17)
        button.layer.cornerRadius = 12

        button.heightAnchor.constraint(
            equalToConstant: 52
        ).isActive = true

        return button
    }

    @objc func openAddTrade() {

        let controller = AddTradeViewController()

        controller.modalPresentationStyle = .fullScreen

        controller.onSave = { [weak self] in
            self?.refreshDashboard()
        }

        present(controller, animated: true)
    }
    @objc func openTradeHistory() {

        let controller = TradeHistoryViewController()

        controller.modalPresentationStyle = .fullScreen

        present(controller, animated: true)
    }
}
