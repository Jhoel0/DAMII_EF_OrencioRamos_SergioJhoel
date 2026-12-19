import UIKit
import FirebaseAuth

final class LoginViewController: UIViewController {
    private let emailField = AppStyle.field("Correo electrónico")
    private let passwordField = AppStyle.field("Contraseña")
    private let submit = AppStyle.button("Ingresar")
    private let status = AppStyle.label("")
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Login"
        view.backgroundColor = AppStyle.canvas
        emailField.keyboardType = .emailAddress
        emailField.textContentType = .emailAddress
        emailField.autocapitalizationType = .none
        emailField.autocorrectionType = .no
        emailField.text = UserDefaults.standard.string(forKey: "kUsuario")
        passwordField.isSecureTextEntry = true
        passwordField.textContentType = .password
        submit.addTarget(self, action: #selector(ingresar), for: .touchUpInside)
        let heading = AppStyle.label(AppStyle.brand, size: 29, bold: true)
        let subheading = AppStyle.label("Accede a tus datos personales.")
        let fields = UIStackView(arrangedSubviews: [emailField, passwordField, submit, status])
        fields.axis = .vertical
        fields.spacing = 16
        status.textAlignment = .center
        let stack = UIStackView(arrangedSubviews: [heading, subheading, AppStyle.card(fields)])
        stack.axis = .vertical
        stack.spacing = 24
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
            stack.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor)
        ])
    }
    @objc private func ingresar() {
        view.endEditing(true)
        let email = (emailField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let password = passwordField.text ?? ""
        guard email.contains("@"), !password.isEmpty else {
            showError("Escribe un correo y una contraseña.")
            return
        }
        submit.isEnabled = false
        status.text = "Conectando..."
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] _, error in
            guard let self else { return }
            if let error {
                let code = (error as NSError).code
                // Firebase: usuario inexistente o credencial genérica cuando se protege la enumeración.
                if code == 17011 || code == 17004 {
                    self.createAndSignIn(email: email, password: password)
                } else {
                    self.fail(error)
                }
            } else {
                self.openHome(email)
            }
        }
    }
    private func createAndSignIn(email: String, password: String) {
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] _, error in
            guard let self else { return }
            if let error { self.fail(error); return }
            Auth.auth().signIn(withEmail: email, password: password) { [weak self] _, error in
                guard let self else { return }
                if let error { self.fail(error) }
                else { self.openHome(email) }
            }
        }
    }
    private func openHome(_ email: String) {
        UserDefaults.standard.set(email, forKey: "kUsuario")
        submit.isEnabled = true
        status.text = ""
        let home = storyboard!.instantiateViewController(withIdentifier: "Home")
        navigationController?.pushViewController(home, animated: true)
    }
    private func fail(_ error: Error) {
        submit.isEnabled = true
        status.text = ""
        showError(error.localizedDescription)
    }
    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Error al iniciar sesión", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alert, animated: true)
    }
}
