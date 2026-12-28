//
//  ProfileViewController.swift
//  CampusEvents
//
//  Created by Ann Kiritseva on 27.12.2026.
//

import UIKit

final class ProfileViewController: UIViewController {

    private let userRepository = UserRepository()

    private var currentUser: UserEntity?

    private let nameField = UITextField()
    private let facultyField = UITextField()
    private let groupField = UITextField()
    private let courseField = UITextField()
    private let emailLabel = UILabel()
    private let roleLabel = UILabel()

    private let saveButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        setupKeyboardDismissOnTap()
        setupUI()
        loadUser()
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Профиль"

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        configureField(nameField, placeholder: "Имя")
        configureField(facultyField, placeholder: "Факультет")
        configureField(groupField, placeholder: "Группа")
        configureField(courseField, placeholder: "Курс")
        courseField.keyboardType = .numberPad

        emailLabel.textColor = .secondaryLabel
        roleLabel.textColor = .secondaryLabel

        var config = UIButton.Configuration.filled()
        config.title = "Сохранить изменения"
        config.cornerStyle = .large
        saveButton.configuration = config
        saveButton.addTarget(
            self,
            action: #selector(saveProfile),
            for: .touchUpInside
        )

        [
            nameField,
            facultyField,
            groupField,
            courseField,
            emailLabel,
            roleLabel,
            saveButton
        ].forEach { stack.addArrangedSubview($0) }

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor,
                constant: 30
            ),
            stack.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 20
            ),
            stack.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -20
            )
        ])
    }

    private func configureField(
        _ field: UITextField,
        placeholder: String
    ) {
        field.placeholder = placeholder
        field.borderStyle = .roundedRect
        field.autocapitalizationType = .sentences
        field.heightAnchor.constraint(equalToConstant: 48).isActive = true
    }

    private func loadUser() {
        guard let user = CurrentUser.fetch() else {
            showAlert("Не удалось загрузить профиль")
            return
        }

        currentUser = user

        nameField.text = user.name
        facultyField.text = user.faculty
        groupField.text = user.group
        courseField.text = String(user.course)
        emailLabel.text = user.email
        roleLabel.text = user.role
    }

    @objc private func saveProfile() {
        print("Name: '\(nameField.text ?? "nil")'")
        print("Faculty: '\(facultyField.text ?? "nil")'")
        print("Group: '\(groupField.text ?? "nil")'")
        print("Course: '\(courseField.text ?? "nil")'")
        print("Course Int16: \(Int16(courseField.text ?? "") as Any)")
        guard let user = currentUser,
              let name = nameField.text, !name.isEmpty,
              let faculty = facultyField.text, !faculty.isEmpty,
              let group = groupField.text, !group.isEmpty,
              let courseText = courseField.text,
              let course = Int16(courseText) else {
            showAlert("Заполните все поля корректно")
            return
        }

        do {
            try userRepository.update(
                user,
                name: name,
                faculty: faculty,
                group: group,
                course: course,
                email: user.email ?? "",
                role: user.role ?? "",
                avatarPath: user.avatarPath
            )
            showAlert("Профиль успешно oбновлён")

        } catch {
            showAlert(error.localizedDescription)
        }
    }

    private func showAlert(_ message: String) {
        let alert = UIAlertController(
            title: "Campus Events",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
