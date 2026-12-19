import UIKit
import FirebaseAuth
import FirebaseFirestore

final class HomeViewController: UIViewController {
    private let db = Firestore.firestore()
    private let addressField = AppStyle.field("Dirección")
    private let phoneField = AppStyle.field("Teléfono")
    private let saveButton = AppStyle.button("Guardar")
    private let deleteButton = AppStyle.button("Eliminar", secondary: true)
    private let listButton = AppStyle.button("Lista")
    private let logoutButton = AppStyle.button("Cerrar sesión", secondary: true)
    private let status = AppStyle.label("")
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Home"
        navigationItem.hidesBackButton = true
        view.backgroundColor = AppStyle.canvas
        phoneField.keyboardType = .phonePad
        saveButton.addTarget(self, action: #selector(guardar), for: .touchUpInside)
        deleteButton.addTarget(self, action: #selector(eliminar), for: .touchUpInside)
        listButton.addTarget(self, action: #selector(abrirLista), for: .touchUpInside)
        logoutButton.addTarget(self, action: #selector(cerrarSesion), for: .touchUpInside)
        status.textAlignment = .center
        let heading = AppStyle.label("Mis datos", size: 32, bold: true)
        let subtitle = AppStyle.label("Dirección y teléfono guardados en la nube")
        let fields = UIStackView(arrangedSubviews: [addressField, phoneField, saveButton, deleteButton, listButton, logoutButton, status])
        fields.axis = .vertical
        fields.spacing = 15
        let stack = UIStackView(arrangedSubviews: [heading, subtitle, AppStyle.card(fields)])
        stack.axis = .vertical
        stack.spacing = 24
        stack.translatesAutoresizingMaskIntoConstraints = false
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        scroll.addSubview(stack)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 28),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -28),
            stack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -24)
        ])
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        recargar()
    }
    @objc private func guardar() {
        view.endEditing(true)
        guard let email = Auth.auth().currentUser?.email else { return }
        db.collection("users").document(email).setData([
            "provider": "password",
            "address": addressField.text ?? "",
            "phone": phoneField.text ?? ""
        ]) { [weak self] error in
            if let error { self?.status.text = error.localizedDescription }
            else { self?.status.text = "Datos guardados en Firestore" }
        }
    }
    func recargar() {
        guard let email = Auth.auth().currentUser?.email else { return }
        db.collection("users").document(email).getDocument { [weak self] snapshot, error in
            guard let self else { return }
            if let error { self.status.text = error.localizedDescription; return }
            let data = snapshot?.data()
            self.addressField.text = data?["address"] as? String ?? ""
            self.phoneField.text = data?["phone"] as? String ?? ""
            self.status.text = data == nil ? "Sin datos guardados" : "Datos recuperados"
        }
    }
    @objc private func eliminar() {
        guard let email = Auth.auth().currentUser?.email else { return }
        db.collection("users").document(email).delete { [weak self] error in
            guard let self else { return }
            if let error { self.status.text = error.localizedDescription }
            else { self.recargar() }
        }
    }
    @objc private func abrirLista() {
        let list = storyboard!.instantiateViewController(withIdentifier: "Lista")
        navigationController?.pushViewController(list, animated: true)
    }
    @objc private func cerrarSesion() {
        do {
            try Auth.auth().signOut()
            UserDefaults.standard.removeObject(forKey: "kUsuario")
            let login = storyboard!.instantiateViewController(withIdentifier: "Login")
            navigationController?.setViewControllers([login], animated: true)
        } catch {
            status.text = error.localizedDescription
        }
    }
}
