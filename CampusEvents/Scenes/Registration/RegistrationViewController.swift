//
//  RegistrationViewController.swift
//  CampusEvents
//
//  Created by Ann Kiritseva on 27.12.2026.
//

import UIKit

final class RegistrationViewController: UIViewController {

    var onRegistered: (() -> Void)?

    private let userRepository = UserRepository()

    private let nameField = UITextField()
    private let facultyField = UITextField()
    private let groupField = UITextField()
    private let courseField = UITextField()
    private let emailField = UITextField()

    private let registerButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        setupKeyboardDismissOnTap()
        setupUI()
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Регистрация"

        let titleLabel = UILabel()
        titleLabel.text = "Добро пожаловать!"
        titleLabel.font = .boldSystemFont(ofSize: 26)
        titleLabel.textAlignment = .center

        let subtitleLabel = UILabel()
        subtitleLabel.text = "Заполните данные студента"
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.textAlignment = .center

        configureField(nameField, placeholder: "Имя")
        configureField(facultyField, placeholder: "Факультет")
        configureField(groupField, placeholder: "Группа")
        configureField(courseField, placeholder: "Курс")
        configureField(emailField, placeholder: "Email")

        courseField.keyboardType = .numberPad
        let toolbar = UIToolbar()
        toolbar.sizeToFit()

        let doneButton = UIBarButtonItem(
            title: "Готово",
            style: .done,
            target: self,
            action: #selector(dismissKeyboard)
        )

        toolbar.items = [
            UIBarButtonItem(systemItem: .flexibleSpace),
            doneButton
        ]

        courseField.inputAccessoryView = toolbar
        emailField.inputAccessoryView = toolbar
        emailField.keyboardType = .emailAddress
        emailField.autocapitalizationType = .none

        registerButton.setTitle("Зарегистрироваться", for: .normal)
        registerButton.titleLabel?.font = .boldSystemFont(ofSize: 17)
        registerButton.backgroundColor = .systemBlue
        registerButton.tintColor = .white
        registerButton.layer.cornerRadius = 12
        registerButton.heightAnchor.constraint(equalToConstant: 52).isActive = true
        registerButton.addTarget(
            self,
            action: #selector(registerUser),
            for: .touchUpInside
        )

        let stack = UIStackView(arrangedSubviews: [
            titleLabel,
            subtitleLabel,
            nameField,
            facultyField,
            groupField,
            courseField,
            emailField,
            registerButton
        ])

        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            nameField.heightAnchor.constraint(equalToConstant: 48),
            facultyField.heightAnchor.constraint(equalToConstant: 48),
            groupField.heightAnchor.constraint(equalToConstant: 48),
            courseField.heightAnchor.constraint(equalToConstant: 48),
            emailField.heightAnchor.constraint(equalToConstant: 48)
        ])
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    private func configureField(
        _ field: UITextField,
        placeholder: String
    ) {
        field.placeholder = placeholder
        field.borderStyle = .roundedRect
        field.autocorrectionType = .no
    }

    @objc private func registerUser() {
        let name = nameField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let faculty = facultyField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let group = groupField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let courseText = courseField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let email = emailField.text?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""

        guard !name.isEmpty,
              !faculty.isEmpty,
              !group.isEmpty,
              !email.isEmpty,
              email.contains("@"),
              let course = Int16(courseText),
              (1...6).contains(course) else {
            showAlert("Заполните все поля корректно. Курс должен быть от 1 до 6.")


return
        }

        do {
            let users = try userRepository.fetchAll()

            guard !users.contains(where: {
                $0.email?.lowercased() == email
            }) else {
                showAlert("Пользователь с таким email уже зарегистрирован.")
                return
            }

            try userRepository.create(
                name: name,
                faculty: faculty,
                group: group,
                course: course,
                email: email,
                role: "Student"
            )

            UserDefaults.standard.set(email, forKey: "currentUserEmail")

            onRegistered?()

        } catch {
            showAlert(error.localizedDescription)
        }
    }
    
    override func touchesBegan(
        _ touches: Set<UITouch>,
        with event: UIEvent?
    ) {
        view.endEditing(true)
        super.touchesBegan(touches, with: event)
    }

    private func showAlert(_ message: String) {
        let alert = UIAlertController(
            title: "Регистрация",
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
