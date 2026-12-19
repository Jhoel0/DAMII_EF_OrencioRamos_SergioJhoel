import UIKit

enum AppStyle {
    static let accent = UIColor(red: 54/255, green: 94/255, blue: 112/255, alpha: 1)
    static let canvas = UIColor(red: 239/255, green: 247/255, blue: 248/255, alpha: 1)
    static let ink = UIColor(red: 29/255, green: 61/255, blue: 74/255, alpha: 1)
    static let brand = "Órbita"
    static let owner = "SERGIO ORENCIO RAMOS"
    static let radius: CGFloat = 23
    static func field(_ placeholder: String) -> UITextField {
        let field = UITextField()
        field.placeholder = placeholder
        field.backgroundColor = .white
        field.textColor = ink
        field.tintColor = accent
        field.layer.cornerRadius = radius
        field.layer.borderWidth = 1
        field.layer.borderColor = accent.withAlphaComponent(0.2).cgColor
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 1))
        field.leftViewMode = .always
        field.heightAnchor.constraint(equalToConstant: 52).isActive = true
        return field
    }
    static func button(_ title: String, secondary: Bool = false) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        button.tintColor = secondary ? .white : .white
        button.backgroundColor = secondary ? ink : accent
        button.layer.cornerRadius = radius
        button.heightAnchor.constraint(equalToConstant: 52).isActive = true
        return button
    }
    static func label(_ text: String, size: CGFloat = 15, bold: Bool = false) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = ink
        label.numberOfLines = 0
        label.font = .systemFont(ofSize: size, weight: bold ? .bold : .regular)
        return label
    }
    static func card(_ content: UIView) -> UIView {
        let card = UIView()
        card.backgroundColor = .white
        card.layer.cornerRadius = radius + 5
        card.layer.shadowColor = ink.cgColor
        card.layer.shadowOpacity = 0.09
        card.layer.shadowRadius = 12
        content.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(content)
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            content.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            content.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            content.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20)
        ])
        return card
    }
}
