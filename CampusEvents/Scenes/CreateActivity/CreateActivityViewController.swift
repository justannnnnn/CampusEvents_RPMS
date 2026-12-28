//
//  CreateActivityViewController.swift
//  CampusEvents
//
//  Created by Ann Kiritseva on 27.12.2026.
//

import UIKit
import PhotosUI

final class CreateActivityViewController: UIViewController, PHPickerViewControllerDelegate {

    private let activityRepository = ActivityRepository()
    private let userRepository = UserRepository()
    private let organizerEmail = "test@campus-events.com"

    private let titleField = UITextField()
    private let detailsField = UITextView()
    private let placeField = UITextField()
    private let categoryField = UITextField()
    private let datePicker = UIDatePicker()
    private let saveButton = UIButton(type: .system)
    private let imageView = UIImageView()
    private var selectedImage: UIImage?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupKeyboardDismissOnTap()
        setupUI()
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Создать мероприятие"

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false

        configureField(titleField, placeholder: "Название мероприятия")
        configureField(placeField, placeholder: "Место проведения")
        configureField(categoryField, placeholder: "Категория")

        detailsField.font = .systemFont(ofSize: 16)
        detailsField.layer.borderWidth = 1
        detailsField.layer.borderColor = UIColor.separator.cgColor
        detailsField.layer.cornerRadius = 8
        detailsField.heightAnchor.constraint(equalToConstant: 120).isActive = true
        
        imageView.image = UIImage(systemName: "photo")
        imageView.tintColor = .secondaryLabel
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = .secondarySystemBackground
        imageView.layer.cornerRadius = 12
        imageView.heightAnchor.constraint(equalToConstant: 180).isActive = true

        let imageButton = UIButton(type: .system)
        imageButton.setTitle("Выбрать фотографию", for: .normal)
        imageButton.addTarget(
            self,
            action: #selector(selectImage),
            for: .touchUpInside
        )

        datePicker.datePickerMode = .dateAndTime
        datePicker.minimumDate = Date()
        datePicker.preferredDatePickerStyle = .compact

        var config = UIButton.Configuration.filled()
        config.title = "Создать мероприятие"
        config.cornerStyle = .large
        saveButton.configuration = config
        saveButton.addTarget(
            self,
            action: #selector(createActivity),
            for: .touchUpInside
        )

        [
            titleField,
            detailsField,
            imageView,
            imageButton,
            placeField,
            categoryField,
            datePicker,
            saveButton
        ].forEach { stack.addArrangedSubview($0) }

        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -20),
            stack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -40)
        ])
    }

    private func configureField(
        _ field: UITextField,
        placeholder: String
    ) {
        field.placeholder = placeholder
        field.borderStyle = .roundedRect
        field.heightAnchor.constraint(equalToConstant: 48).isActive = true
    }

    @objc private func createActivity() {
        guard let title = titleField.text, !title.isEmpty,
              let details = detailsField.text, !details.isEmpty,
              let place = placeField.text, !place.isEmpty,
              let category = categoryField.text, !category.isEmpty else {
            showAlert("Заполните все поля")
            return
        }

        do {
            guard let organizer = CurrentUser.fetch() else {
                showAlert("Не удалось определить пользователя")
                return
            }
            
            let imagePath = try selectedImage.map {
                try ImageManager.shared.save($0)
            }

            _ = try activityRepository.create(
                title: title,
                details: details,
                place: place,
                date: datePicker.date,
                category: category,
                organizer: organizer,
                imagePath: imagePath
            )

            showAlert("Мероприятие создано") {
                self.navigationController?.popViewController(animated: true)
            }

        } catch {
            showAlert(error.localizedDescription)
        }
    }

    private func showAlert(
        _ message: String,
        completion: (() -> Void)? = nil
    ) {
        let alert = UIAlertController(
            title: "Campus Events",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(
            UIAlertAction(title: "OK", style: .default) { _ in
                completion?()
            }
        )
        present(alert, animated: true)
    }
    
    @objc private func selectImage() {
        var configuration = PHPickerConfiguration()
        configuration.filter = .images
        configuration.selectionLimit = 1

        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    func picker(
        _ picker: PHPickerViewController,
        didFinishPicking results: [PHPickerResult]
    ) {
        picker.dismiss(animated: true)

        guard let provider = results.first?.itemProvider,
              provider.canLoadObject(ofClass: UIImage.self) else {
            return
        }

        provider.loadObject(ofClass: UIImage.self) { [weak self] image, _ in
            guard let image = image as? UIImage else { return }

            DispatchQueue.main.async {
                self?.selectedImage = image
                self?.imageView.image = image
            }
        }
    }
}
