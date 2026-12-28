//
//  HistoryViewController.swift
//  CampusEvents
//
//  Created by Ann Kiritseva on 16.11.2026.
//

import UIKit

final class HistoryViewController: UIViewController {

    private let attendanceRepository = AttendanceRepository()
    private let userRepository = UserRepository()

    private var activities: [ActivityEntity] = []

    private let collectionView: UICollectionView = {
        let layout = UICollectionViewCompositionalLayout { _, _ in
            let itemSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1),
                heightDimension: .estimated(190)
            )

            let item = NSCollectionLayoutItem(
                layoutSize: itemSize
            )

            let group = NSCollectionLayoutGroup.vertical(
                layoutSize: itemSize,
                subitems: [item]
            )

            let section = NSCollectionLayoutSection(
                group: group
            )

            section.contentInsets = NSDirectionalEdgeInsets(
                top: 16,
                leading: 16,
                bottom: 16,
                trailing: 16
            )

            section.interGroupSpacing = 12

            return section
        }

        return UICollectionView(
            frame: .zero,
            collectionViewLayout: layout
        )
    }()

    private let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "Вы пока не записались ни на одно мероприятие"
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 16)
        label.numberOfLines = 0
        return label
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        setupCollectionView()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        loadActivities()
    }

    // MARK: - UI

    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Мои записи"

        collectionView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor
            ),
            collectionView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor
            ),
            collectionView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor
            ),
            collectionView.bottomAnchor.constraint(
                equalTo: view.bottomAnchor
            ),
        ])
    }

    private func setupCollectionView() {
        collectionView.backgroundColor = .systemBackground

        collectionView.register(
            ActivityCell.self,
            forCellWithReuseIdentifier: ActivityCell.reuseIdentifier
        )

        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.backgroundView = emptyStateLabel
    }

    // MARK: - Data

    private func loadActivities() {
        do {
            let users = try userRepository.fetchAll()

            guard let user = CurrentUser.fetch() else {
                activities = []
                collectionView.reloadData()
                return
            }

            let attendances = try attendanceRepository.fetch(user: user)
            activities = attendances.compactMap { $0.activity }
            emptyStateLabel.text =
                "Вы пока не записались ни на одно мероприятие"

            emptyStateLabel.isHidden = !activities.isEmpty

            collectionView.reloadData()

            print(
                "History: loaded \(activities.count) registered activities"
            )

        } catch {
            activities = []
            emptyStateLabel.text =
                "Не удалось загрузить ваши записи"

            emptyStateLabel.isHidden = false
            collectionView.reloadData()

            print(
                "History loading error: \(error.localizedDescription)"
            )
        }
    }
}

// MARK: - UICollectionViewDataSource

extension HistoryViewController: UICollectionViewDataSource {

    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        activities.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {

        guard
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: ActivityCell.reuseIdentifier,
                for: indexPath
            ) as? ActivityCell
        else {
            return UICollectionViewCell()
        }

        let activity = activities[indexPath.item]
        cell.configure(with: activity)

        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension HistoryViewController: UICollectionViewDelegate {

    func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        guard activities.indices.contains(indexPath.item) else {
            return
        }

        let activity = activities[indexPath.item]

        let detailsViewController = ActivityDetailsViewController(
            activity: activity
        )

        navigationController?.pushViewController(
            detailsViewController,
            animated: true
        )

        collectionView.deselectItem(
            at: indexPath,
            animated: true
        )
    }
}
