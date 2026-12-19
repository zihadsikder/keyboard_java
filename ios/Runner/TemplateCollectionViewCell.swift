// TemplateCollectionViewCell.swift
import UIKit

class TemplateCollectionViewCell: UICollectionViewCell {
    private let nameLabel: UILabel

    override init(frame: CGRect) {
        nameLabel = UILabel()
        super.init(frame: frame)
        setupViews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupViews() {
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(nameLabel)
        contentView.backgroundColor = .lightGray
        contentView.layer.cornerRadius = 8

        NSLayoutConstraint.activate([
            nameLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            nameLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    func configure(with template: TemplateModel) {
        nameLabel.text = template.name
    }
}