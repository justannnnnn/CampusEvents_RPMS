//
//  ActivityDetailsViewController.swift
//  CampusEvents
//
//  Created by Ann Kiritseva on 16.11.2026.
//

import UIKit

final class ActivityDetailsViewController: UIViewController {

    private let activity: ActivityEntity

    private let attendanceRepository = AttendanceRepository()
    private let userRepository = UserRepository()
    private let ratingRepository = RatingRepository()

    private var currentUser: UserEntity?
    private var isRegistered = false
    private var selectedRating: Int = 0

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private let titleLabel = UILabel()
    private let categoryLabel = UILabel()
    private let dateLabel = UILabel()
    private let placeLabel = UILabel()
    private let organizerLabel = UILabel()
    private let detailsLabel = UILabel()
    private let activityImageView = UIImageView()

    private let registerButton = UIButton(type: .system)

    private let ratingTitleLabel = UILabel()
    private let ratingStack = UIStackView()
    private let commentTextView = UITextView()
    private let submitRatingButton = UIButton(type: .system)
    private let existingRatingLabel = UILabel()

    private var ratingButtons: [UIButton] = []

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "d MMMM yyyy, HH:mm"
        return formatter
    }()

    init(activity: ActivityEntity) {
        self.activity = activity
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        setupKeyboardDismissOnTap()
        setupUI()
        configure()
        loadRegistrationState()
        loadExistingRating()
    }

    // MARK: - UI

    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Мероприятие"
        navigationItem.largeTitleDisplayMode = .never

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        registerButton.translatesAutoresizingMaskIntoConstraints = false

        contentStack.axis = .vertical
        contentStack.spacing = 20
        contentStack.alignment = .fill

        titleLabel.font = .boldSystemFont(ofSize: 26)
        titleLabel.numberOfLines = 0

        categoryLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        categoryLabel.textColor = .systemBlue

        dateLabel.font = .systemFont(ofSize: 16)
        dateLabel.textColor = .secondaryLabel

        placeLabel.font = .systemFont(ofSize: 16)
        placeLabel.textColor = .secondaryLabel

        organizerLabel.font = .systemFont(ofSize: 16)
        organizerLabel.textColor = .secondaryLabel

        activityImageView.contentMode = .scaleAspectFill
        activityImageView.clipsToBounds = true
        activityImageView.layer.cornerRadius = 14
        activityImageView.heightAnchor.constraint(equalToConstant: 220).isActive = true

        detailsLabel.font = .systemFont(ofSize: 17)
        detailsLabel.numberOfLines = 0

        var buttonConfiguration = UIButton.Configuration.filled()
        buttonConfiguration.title = "Записаться"
        buttonConfiguration.cornerStyle = .large
        buttonConfiguration.baseBackgroundColor = .systemBlue

        registerButton.configuration = buttonConfiguration
        registerButton.addTarget(
            self,
            action: #selector(registerButtonTapped),
            for: .touchUpInside
        )

        setupRatingUI()

        [
            activityImageView,
            categoryLabel,
            titleLabel,
            dateLabel,
            placeLabel,
            organizerLabel,
            detailsLabel,
            ratingTitleLabel,
            ratingStack,
            existingRatingLabel,
            commentTextView,
            submitRatingButton
        ].forEach {
            contentStack.addArrangedSubview($0)
        }

        view.addSubview(scrollView)


scrollView.addSubview(contentStack)
        view.addSubview(registerButton)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(
                equalTo: registerButton.topAnchor,
                constant: -16
            ),

            contentStack.topAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.topAnchor,
                constant: 24
            ),
            contentStack.leadingAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.leadingAnchor,
                constant: 20
            ),
            contentStack.trailingAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.trailingAnchor,
                constant: -20
            ),
            contentStack.bottomAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.bottomAnchor,
                constant: -24
            ),
            contentStack.widthAnchor.constraint(
                equalTo: scrollView.frameLayoutGuide.widthAnchor,
                constant: -40
            ),

            registerButton.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 20
            ),
            registerButton.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -20
            ),
            registerButton.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor,
                constant: -12
            ),
            registerButton.heightAnchor.constraint(equalToConstant: 52)
        ])
    }

    private func setupRatingUI() {
        ratingTitleLabel.text = "Оцените мероприятие"
        ratingTitleLabel.font = .boldSystemFont(ofSize: 21)
        ratingTitleLabel.numberOfLines = 0

        ratingStack.axis = .horizontal
        ratingStack.spacing = 12
        ratingStack.alignment = .center
        ratingStack.distribution = .equalSpacing

        for index in 1...5 {
            let button = UIButton(type: .system)
            button.setImage(
                UIImage(systemName: "star"),
                for: .normal
            )
            button.tintColor = .systemOrange
            button.tag = index
            button.addTarget(
                self,
                action: #selector(ratingButtonTapped(_:)),
                for: .touchUpInside
            )

            ratingButtons.append(button)
            ratingStack.addArrangedSubview(button)
        }

        existingRatingLabel.font = .systemFont(ofSize: 14)
        existingRatingLabel.textColor = .secondaryLabel
        existingRatingLabel.numberOfLines = 0

        commentTextView.font = .systemFont(ofSize: 16)
        commentTextView.layer.borderWidth = 1
        commentTextView.layer.borderColor = UIColor.separator.cgColor
        commentTextView.layer.cornerRadius = 10
        commentTextView.text = ""
        commentTextView.heightAnchor.constraint(equalToConstant: 100).isActive = true

        var configuration = UIButton.Configuration.filled()
        configuration.title = "Отправить оценку"
        configuration.cornerStyle = .large
        configuration.baseBackgroundColor = .systemOrange

        submitRatingButton.configuration = configuration
        submitRatingButton.heightAnchor.constraint(equalToConstant: 48).isActive = true
        submitRatingButton.addTarget(
            self,
            action: #selector(submitRating),
            for: .touchUpInside
        )
    }

    // MARK: - Configure

    private func configure() {
        titleLabel.text = activity.title
        categoryLabel.text = activity.category

        dateLabel.text = "📅 \(dateFormatter.string(from: activity.date ?? Date.now))"
        placeLabel.text = "📍 \(activity.place ?? "Место не указано")"

        organizerLabel.text =


"""
        Организатор: \(activity.organizer?.name ?? "Не указан")
        """

        detailsLabel.text = activity.details

        activityImageView.image = ImageManager.shared.load(activity.imagePath)
            ?? UIImage(systemName: "photo")
    }

    // MARK: - Registration

    private func loadRegistrationState() {
        guard let user = CurrentUser.fetch() else {
            showError("Не удалось определить пользователя")
            return
        }

        currentUser = user

        do {
            isRegistered = try attendanceRepository.fetch(
                user: user,
                activity: activity
            ) != nil

            updateRegisterButton()
        } catch {
            showError(error.localizedDescription)
        }
    }

    @objc private func registerButtonTapped() {
        guard let currentUser else {
            showError("Не удалось определить пользователя")
            return
        }

        do {
            try attendanceRepository.create(
                user: currentUser,
                activity: activity
            )

            isRegistered = true
            updateRegisterButton()

            showSuccess("Вы успешно записались на мероприятие!")
        } catch {
            showError(error.localizedDescription)
        }
    }

    private func updateRegisterButton() {
        var configuration = registerButton.configuration

        configuration?.title = isRegistered
            ? "Вы записаны"
            : "Записаться"

        configuration?.baseBackgroundColor = isRegistered
            ? .systemGreen
            : .systemBlue

        registerButton.configuration = configuration
        registerButton.isEnabled = !isRegistered
    }

    // MARK: - Rating

    @objc private func ratingButtonTapped(_ sender: UIButton) {
        selectedRating = sender.tag
        updateRatingStars()
    }

    private func updateRatingStars() {
        for button in ratingButtons {
            let imageName = button.tag <= selectedRating
                ? "star.fill"
                : "star"

            button.setImage(
                UIImage(systemName: imageName),
                for: .normal
            )
        }
    }

    private func loadExistingRating() {
        guard let user = CurrentUser.fetch() else { return }

        do {
            guard let rating = try ratingRepository.fetch(
                user: user,
                activity: activity
            ) else {
                return
            }

            selectedRating = Int(rating.score)
            updateRatingStars()

            commentTextView.text = rating.comment

            existingRatingLabel.text = "Ваша оценка: \(rating.score) из 5"

        } catch {
            showError(error.localizedDescription)
        }
    }

    @objc private func submitRating() {
        guard let currentUser else {
            showError("Не удалось определить пользователя")
            return
        }

        guard isRegistered else {
            showError("Сначала запишитесь на мероприятие")
            return
        }

        guard selectedRating > 0 else {
            showError("Выберите оценку от 1 до 5 звёзд")
            return
        }

        do {
            try ratingRepository.save(
                user: currentUser,
                activity: activity,
                score: Int16(selectedRating),
                comment: commentTextView.text.trimmingCharacters(
                    in: .whitespacesAndNewlines
                ).isEmpty ? nil : commentTextView.text
            )

            existingRatingLabel.text = "Ваша оценка: \(selectedRating) из 5"

            showSuccess("Спасибо за вашу оценку!")

        } catch {
            showError(error.localizedDescription)
        }
    }

    // MARK: - Alerts

    private func showSuccess(_ message: String) {
        let alert = UIAlertController(
            title: "Готово!",
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(title: "Отлично", style:


.default)
        )

        present(alert, animated: true)
    }

    private func showError(_ message: String) {
        let alert = UIAlertController(
            title: "Ошибка",
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(title: "OK", style: .default)
        )

        present(alert, animated: true)
    }
}
