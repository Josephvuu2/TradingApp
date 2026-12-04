//
//  TradeDetailViewController.swift
//  TradingApp
//
//  Created by Joseph Vu on 11/30/26.
//

import UIKit

class TradeDetailViewController: UIViewController {

    var trade: Trade!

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

    override func viewDidLoad() {
        super.viewDidLoad()

        overrideUserInterfaceStyle = .dark
        view.backgroundColor = backgroundColor

        setupScreen()
        refreshDetails()
    }

    func setupScreen() {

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

    func refreshDetails() {

        for item in stack.arrangedSubviews {
            stack.removeArrangedSubview(item)
            item.removeFromSuperview()
        }

        let backButton = makeButton(
            "‹ Back to Trade History",
            color: backgroundColor
        )

        backButton.setTitleColor(accentColor, for: .normal)
        backButton.contentHorizontalAlignment = .left

        backButton.addTarget(
            self,
            action: #selector(goBack),
            for: .touchUpInside
        )

        stack.addArrangedSubview(backButton)

        let title = makeLabel("Trade Details", size: 32)
        stack.addArrangedSubview(title)

        stack.addArrangedSubview(
            makeLabel(trade.symbol, size: 28)
        )

        let profit = trade.profitLoss

        let profitLabel = makeLabel(
            trade.isOpen ? "Open Trade" : signedMoney(profit),
            size: 36
        )

        profitLabel.textColor = trade.isOpen
            ? .systemOrange
            : profit > 0 ? accentColor
            : profit < 0 ? .systemRed : .white

        stack.addArrangedSubview(profitLabel)

        addDetail("Status", trade.isOpen ? "Open" : "Closed")
        addDetail("Direction", trade.direction)
        addDetail("Entry Price", money(trade.entryPrice))

        addDetail(
            "Exit Price",
            trade.exitPrice.map { money($0) } ?? "Not closed"
        )

        addDetail(
            "Quantity",
            String(format: "%g", trade.quantity)
        )

        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short

        addDetail(
            "Date Recorded",
            formatter.string(from: trade.date)
        )

        if let closedDate = trade.closedDate {
            addDetail(
                "Date Closed",
                formatter.string(from: closedDate)
            )
        }

        if trade.isOpen {

            let closeButton = makeButton(
                "Close Trade",
                color: accentColor
            )

            closeButton.setTitleColor(.black, for: .normal)

            closeButton.addTarget(
                self,
                action: #selector(closeTrade),
                for: .touchUpInside
            )

            stack.addArrangedSubview(closeButton)
        }

        let deleteButton = makeButton(
            "Delete Trade",
            color: .systemRed
        )

        deleteButton.addTarget(
            self,
            action: #selector(deleteTrade),
            for: .touchUpInside
        )

        stack.addArrangedSubview(deleteButton)
    }

    func addDetail(_ title: String, _ value: String) {

        let titleLabel = makeLabel(title, size: 14)
        titleLabel.textColor = .lightGray

        let valueLabel = makeLabel(value, size: 20)

        let card = UIStackView(
            arrangedSubviews: [titleLabel, valueLabel]
        )

        card.axis = .vertical
        card.spacing = 8
        card.backgroundColor = cardColor
        card.layer.cornerRadius = 12

        card.isLayoutMarginsRelativeArrangement = true
        card.layoutMargins = UIEdgeInsets(
            top: 14, left: 16, bottom: 14, right: 16
        )

        stack.addArrangedSubview(card)
    }

    func makeLabel(
        _ text: String,
        size: CGFloat
    ) -> UILabel {

        let label = UILabel()
        label.text = text
        label.textColor = .white
        label.font = .boldSystemFont(ofSize: size)
        label.numberOfLines = 0

        return label
    }

    func makeButton(
        _ title: String,
        color: UIColor
    ) -> UIButton {

        let button = UIButton(type: .system)

        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = color
        button.layer.cornerRadius = 12
        button.titleLabel?.font = .boldSystemFont(ofSize: 17)

        button.heightAnchor.constraint(
            equalToConstant: 52
        ).isActive = true

        return button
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
        return amount > 0
            ? "+" + money(amount)
            : money(amount)
    }

    @objc func closeTrade() {

        let alert = UIAlertController(
            title: "Close Trade",
            message: "Enter your exit price.",
            preferredStyle: .alert
        )

        alert.addTextField { field in
            field.placeholder = "Exit Price"
            field.keyboardType = .decimalPad
        }

        alert.addAction(
            UIAlertAction(title: "Cancel", style: .cancel)
        )

        alert.addAction(
            UIAlertAction(title: "Confirm", style: .default) {
                [weak self, weak alert] _ in

                guard let self = self else { return }

                guard let text = alert?.textFields?.first?.text,
                      let price = Double(text),
                      price.isFinite,
                      price > 0 else {

                    self.showError("Enter a valid exit price.")
                    return
                }

                var updatedTrade = self.trade!
                updatedTrade.exitPrice = price
                updatedTrade.closedDate = Date()

                guard updatedTrade.profitLoss.isFinite else {
                    self.showError("The trade amount is too large.")
                    return
                }

                self.trade = updatedTrade
                self.store.updateTrade(updatedTrade)
                self.refreshDetails()
            }
        )

        present(alert, animated: true)
    }

    @objc func deleteTrade() {

        let alert = UIAlertController(
            title: "Delete Trade",
            message: "Are you sure you want to delete this trade?",
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(title: "Cancel", style: .cancel)
        )

        alert.addAction(
            UIAlertAction(title: "Delete", style: .destructive) {
                [weak self] _ in

                guard let self = self else { return }

                self.store.deleteTrade(self.trade)
                self.dismiss(animated: true)
            }
        )

        present(alert, animated: true)
    }

    func showError(_ message: String) {

        let alert = UIAlertController(
            title: "Invalid Price",
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(title: "OK", style: .default)
        )

        present(alert, animated: true)
    }

    @objc func goBack() {
        dismiss(animated: true)
    }
}

