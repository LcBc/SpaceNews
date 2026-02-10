//
//  ViewController.swift
//  SpaceNews
//
//  Created by Luis Barrios on 7/2/26.
//

import UIKit

class ViewController: UIViewController {

    private let initialLabel: UILabel = {
        let label = UILabel()
        label.text = "Space News Initial"
        label.font = .systemFont(
            ofSize: 36,
            weight: .bold
        )
        label.textAlignment = .center
        return label
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }

    private func setupView() {
        view.backgroundColor = .systemBackground
        view.addSubview(initialLabel)

        initialLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            initialLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            initialLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }


}

