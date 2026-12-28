//
//  ActivityCell.swift
//  CampusEvents
//
//  Created by Ann Kiritseva on 16.11.2026.
//

import UIKit

final class ActivityCell: UICollectionViewCell {

    static let reuseIdentifier = "ActivityCell"

    private let cardView = UIView()
    private let contentStack = UIStackView()
    private let activityImageView = UIImageView()

    private let titleLabel = UILabel()
    private let detailsLabel = UILabel()
    private let placeLabel = UILabel()
    private let dateLabel = UILabel()
    private let categoryLabel = UILabel()

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "d MMMM, HH:mm"
        return formatter
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        activityImageView.image = UIImage(systemName: "photo")
    }

    private func setupUI() {
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        cardView.backgroundColor = .secondarySystemBackground
        cardView.layer.cornerRadius = 16
        cardView.clipsToBounds = true

        activityImageView.contentMode = .scaleAspectFill
        activityImageView.clipsToBounds = true
        activityImageView.backgroundColor = .tertiarySystemBackground
        activityImageView.image = UIImage(systemName: "photo")
        activityImageView.tintColor = .secondaryLabel

        titleLabel.font = .boldSystemFont(ofSize: 18)
        titleLabel.numberOfLines = 0

        detailsLabel.font = .systemFont(ofSize: 14)
        detailsLabel.textColor = .secondaryLabel
        detailsLabel.numberOfLines = 3

        placeLabel.font = .systemFont(ofSize: 14)
        placeLabel.textColor = .secondaryLabel

        dateLabel.font = .systemFont(ofSize: 14, weight: .medium)
        dateLabel.textColor = .systemBlue

        categoryLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        categoryLabel.textColor = .systemBlue

        contentStack.axis = .vertical
        contentStack.spacing = 10
        contentStack.alignment = .fill

        [
            categoryLabel,
            titleLabel,
            detailsLabel,
            dateLabel,
            placeLabel
        ].forEach {
            contentStack.addArrangedSubview($0)
        }

        cardView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        activityImageView.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(cardView)
        cardView.addSubview(activityImageView)
        cardView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            activityImageView.topAnchor.constraint(equalTo: cardView.topAnchor),
            activityImageView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor),
            activityImageView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor),
            activityImageView.heightAnchor.constraint(equalToConstant: 170),

            contentStack.topAnchor.constraint(
                equalTo: activityImageView.bottomAnchor,
                constant: 14
            ),
            contentStack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -16)
        ])
    }

    func configure(with activity: ActivityEntity) {
        titleLabel.text = activity.title
        detailsLabel.text = activity.details


placeLabel.text = "📍 \(activity.place ?? "Место не указано")"
        categoryLabel.text = activity.category
        dateLabel.text = dateFormatter.string(from: activity.date ?? Date.now)

        activityImageView.image = ImageManager.shared.load(activity.imagePath)
            ?? UIImage(systemName: "photo")
    }
}
