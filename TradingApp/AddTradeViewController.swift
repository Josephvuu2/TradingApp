//
//  AddTradeViewController.swift
//  TradingApp
//
//  Created by Joseph Vu on 11/25/26.
//

import UIKit

class AddTradeViewController: UIViewController {

    var onSave: (() -> Void)?

    let symbolField = UITextField()
    let entryField = UITextField()
    let exitField = UITextField()
    let quantityField = UITextField()

    let directionControl = UISegmentedControl(
        items: ["Long", "Short"]
    )

    let accentColor = UIColor(
        red: 34/255, green: 197/255, blue: 94/255, alpha: 1
    )

    override func viewDidLoad() {
        super.viewDidLoad()

        overrideUserInterfaceStyle = .dark

        view.backgroundColor = UIColor(
            red: 13/255, green: 21/255, blue: 32/255, alpha: 1
        )

        setupScreen()
    }

    func setupScreen() {

        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.keyboardDismissMode = .interactive

        view.addSubview(scrollView)

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        scrollView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor
            ),
            scrollView.bottomAnchor.constraint(
                equalTo: view.keyboardLayoutGuide.topAnchor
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

        let titleLabel = UILabel()
        titleLabel.text = "Add Trade"
        titleLabel.font = .boldSystemFont(ofSize: 32)
        titleLabel.textColor = .white

        stack.addArrangedSubview(titleLabel)

        let subtitle = UILabel()
        subtitle.text = "Record your trading information"
        subtitle.textColor = .lightGray
        subtitle.font = .systemFont(ofSize: 16)

        stack.addArrangedSubview(subtitle)

        stack.addArrangedSubview(makeLabel("Symbol"))

        configureField(symbolField, placeholder: "Example: AAPL")
        symbolField.autocapitalizationType = .allCharacters
        stack.addArrangedSubview(symbolField)

        stack.addArrangedSubview(makeLabel("Direction"))

        directionControl.selectedSegmentIndex = 0
        directionControl.selectedSegmentTintColor = accentColor
        directionControl.heightAnchor.constraint(
            equalToConstant: 44
        ).isActive = true

        stack.addArrangedSubview(directionControl)

        stack.addArrangedSubview(makeLabel("Entry Price"))

        configureField(entryField, placeholder: "0.00")
        entryField.keyboardType = .decimalPad
        stack.addArrangedSubview(entryField)

        stack.addArrangedSubview(makeLabel("Exit Price"))

        configureField(exitField, placeholder: "Leave blank if open")
        exitField.keyboardType = .decimalPad
        stack.addArrangedSubview(exitField)

        stack.addArrangedSubview(makeLabel("Quantity"))

        configureField(quantityField, placeholder: "Number of shares")
        quantityField.keyboardType = .decimalPad
        stack.addArrangedSubview(quantityField)

        let saveButton = UIButton(type: .system)
        saveButton.setTitle("Save Trade", for: .normal)
        saveButton.backgroundColor = accentColor
        saveButton.setTitleColor(.black, for: .normal)
        saveButton.titleLabel?.font = .boldSystemFont(ofSize: 18)
        saveButton.layer.cornerRadius = 12

        saveButton.heightAnchor.constraint(
            equalToConstant: 52
        ).isActive = true

        saveButton.addTarget(
            self,
            action: #selector(saveTrade),
            for: .touchUpInside
        )

        stack.addArrangedSubview(saveButton)

        let cancelButton = UIButton(type: .system)
        cancelButton.setTitle("Cancel", for: .normal)
        cancelButton.setTitleColor(.lightGray, for: .normal)

        cancelButton.addTarget(
            self,
            action: #selector(cancel),
            for: .touchUpInside
        )

        stack.addArrangedSubview(cancelButton)
    }

    func makeLabel(_ text: String) -> UILabel {

        let label = UILabel()
        label.text = text
        label.textColor = .white
        label.font = .boldSystemFont(ofSize: 15)

        return label
    }

    func configureField(
        _ field: UITextField,
        placeholder: String
    ) {

        field.placeholder = placeholder
        field.textColor = .white
        field.backgroundColor = UIColor(
            red: 28/255, green: 41/255, blue: 57/255, alpha: 1
        )

        field.layer.cornerRadius = 10
        field.font = .systemFont(ofSize: 17)

        field.heightAnchor.constraint(
            equalToConstant: 48
        ).isActive = true

        field.leftView = UIView(
            frame: CGRect(x: 0, y: 0, width: 12, height: 48)
        )

        field.leftViewMode = .always
    }

    @objc func saveTrade() {

        let symbol = (symbolField.text ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()

        guard !symbol.isEmpty,
              let entry = Double(entryField.text ?? ""),
              entry.isFinite,
              entry > 0,
              let quantity = Double(quantityField.text ?? ""),
              quantity.isFinite,
              quantity > 0 else {

            showError("Enter a valid symbol, entry price and quantity.")
            return
        }

        let exitText = (exitField.text ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        var exitPrice: Double? = nil

        if !exitText.isEmpty {

            guard let exit = Double(exitText),
                  exit.isFinite,
                  exit > 0 else {

                showError("Enter a valid exit price.")
                return
            }

            exitPrice = exit
        }

        let direction = directionControl.selectedSegmentIndex == 0
            ? "Long" : "Short"

        var trade = Trade(
            symbol: symbol,
            direction: direction,
            entryPrice: entry,
            exitPrice: exitPrice,
            quantity: quantity
        )

        if exitPrice != nil {
            trade.closedDate = Date()
        }

        guard trade.profitLoss.isFinite else {
            showError("The trade amount is too large.")
            return
        }

        TradeStore.shared.addTrade(trade)

        onSave?()

        dismiss(animated: true)
    }

    func showError(_ message: String) {

        let alert = UIAlertController(
            title: "Invalid Trade",
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(title: "OK", style: .default)
        )

        present(alert, animated: true)
    }

    @objc func cancel() {
        dismiss(animated: true)
    }
}

