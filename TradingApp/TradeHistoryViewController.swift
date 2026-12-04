//
//  TradeHistoryViewController.swift
//  TradingApp
//
//  Created by Joseph Vu on 11/25/26.
//

import UIKit

class TradeHistoryViewController: UIViewController,
    UITableViewDataSource, UITableViewDelegate {

    let store = TradeStore.shared
    let tableView = UITableView()

    let backgroundColor = UIColor(
        red: 13/255, green: 21/255, blue: 32/255, alpha: 1
    )

    let cardColor = UIColor(
        red: 28/255, green: 41/255, blue: 57/255, alpha: 1
    )

    let accentColor = UIColor(
        red: 34/255, green: 197/255, blue: 94/255, alpha: 1
    )

    override func viewDidLoad() {
        super.viewDidLoad()

        overrideUserInterfaceStyle = .dark
        view.backgroundColor = backgroundColor

        setupScreen()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }

    func setupScreen() {

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor,
                constant: 20
            ),
            stack.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 20
            ),
            stack.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -20
            ),
            stack.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor,
                constant: -20
            )
        ])

        let backButton = UIButton(type: .system)
        backButton.setTitle("‹ Back to Dashboard", for: .normal)
        backButton.setTitleColor(accentColor, for: .normal)
        backButton.contentHorizontalAlignment = .left

        backButton.addTarget(
            self,
            action: #selector(goBack),
            for: .touchUpInside
        )

        stack.addArrangedSubview(backButton)

        let titleLabel = UILabel()
        titleLabel.text = "Trade History"
        titleLabel.font = .boldSystemFont(ofSize: 32)
        titleLabel.textColor = .white

        stack.addArrangedSubview(titleLabel)

        let subtitle = UILabel()
        subtitle.text = "View all your recorded trades"
        subtitle.font = .systemFont(ofSize: 16)
        subtitle.textColor = .lightGray

        stack.addArrangedSubview(subtitle)

        tableView.backgroundColor = backgroundColor
        tableView.separatorColor = cardColor
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 90

        stack.addArrangedSubview(tableView)
    }

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {

        return store.trades.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let trade = store.trades[indexPath.row]

        let cell = UITableViewCell(
            style: .subtitle,
            reuseIdentifier: nil
        )

        cell.backgroundColor = cardColor
        cell.textLabel?.text = "\(trade.symbol) - \(trade.direction)"
        cell.textLabel?.textColor = .white
        cell.textLabel?.font = .boldSystemFont(ofSize: 18)

        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "en_US")

        let profit = formatter.string(
            from: NSNumber(value: trade.profitLoss)
        ) ?? "$0.00"

        if trade.isOpen {

            cell.detailTextLabel?.text = "Open Trade"
            cell.detailTextLabel?.textColor = .systemOrange

        } else {

            let prefix = trade.profitLoss > 0 ? "+" : ""

            cell.detailTextLabel?.text = "P/L: \(prefix)\(profit)"

            cell.detailTextLabel?.textColor =
                trade.profitLoss > 0 ? accentColor :
                trade.profitLoss < 0 ? .systemRed : .lightGray
        }

        cell.detailTextLabel?.font = .systemFont(ofSize: 16)

        cell.accessoryType = .disclosureIndicator

        return cell
    }

    @objc func goBack() {
        dismiss(animated: true)
    }
    
    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {

        tableView.deselectRow(
            at: indexPath,
            animated: true
        )

        let controller = TradeDetailViewController()

        controller.trade = store.trades[indexPath.row]

        controller.modalPresentationStyle = .fullScreen

        present(controller, animated: true)
    }
}

