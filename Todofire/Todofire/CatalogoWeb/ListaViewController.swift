import UIKit
import Alamofire
import AlamofireImage

final class ListaViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    @IBOutlet private weak var myTableView: UITableView!

    // Mock propio: cada ítem tiene nombre y URL https (clave "image").
    private let items: [[String: String]] = [
        ["name": "Café",   "image": "https://picsum.photos/id/42/400/400"],
        ["name": "Puente", "image": "https://picsum.photos/id/43/400/400"],
        ["name": "Costa",  "image": "https://picsum.photos/id/44/400/400"],
        ["name": "Taxi",   "image": "https://picsum.photos/id/45/400/400"]
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Lista"
        view.backgroundColor = AppStyle.canvas
        myTableView.backgroundColor = AppStyle.canvas
        myTableView.dataSource = self
        myTableView.delegate = self
        myTableView.rowHeight = 150
        myTableView.tableFooterView = UIView()
        verificarImagenes()
    }

    // AF.request sobre la URL (clave "image") de cada ítem: verifica que responda.
    // Si alguna falla, se avisa una sola vez. La foto se muestra con af.setImage.
    private func verificarImagenes() {
        let group = DispatchGroup()
        var fallos = 0
        for item in items {
            guard let text = item["image"], let url = URL(string: text) else { continue }
            group.enter()
            AF.request(url, method: .head).validate().response { response in
                if response.error != nil { fallos += 1 }
                group.leave()
            }
        }
        group.notify(queue: .main) { [weak self] in
            if fallos > 0 {
                let alert = UIAlertController(title: "Sin conexión",
                                              message: "No se pudieron verificar \(fallos) imagen(es).",
                                              preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
                self?.present(alert, animated: true)
            }
        }
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "itemCell", for: indexPath) as? MyTableViewCell else {
            return UITableViewCell()
        }
        let item = items[indexPath.row]
        cell.myLabel.text = item["name"]
        cell.myLabel.textColor = AppStyle.ink
        cell.myLabel.font = .systemFont(ofSize: 19, weight: .semibold)
        cell.myImage.contentMode = .scaleAspectFill
        cell.myImage.clipsToBounds = true
        cell.myImage.layer.cornerRadius = AppStyle.radius
        if let text = item["image"], let url = URL(string: text) {
            cell.myImage.af.setImage(withURL: url)
        }
        cell.backgroundColor = .white
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 150 }
}
