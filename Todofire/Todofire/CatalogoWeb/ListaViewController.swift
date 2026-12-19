import UIKit
import Alamofire
import AlamofireImage

final class ListaViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    @IBOutlet private weak var myTableView: UITableView!
    private let items = SampleCatalog.items
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Lista"
        view.backgroundColor = AppStyle.canvas
        myTableView.backgroundColor = AppStyle.canvas
        myTableView.dataSource = self
        myTableView.delegate = self
        myTableView.rowHeight = 150
        myTableView.tableFooterView = UIView()
        cargar()
    }
    private func cargar() {
        guard let first = items.first, let url = URL(string: first.image) else { return }
        AF.request(url).validate().response { [weak self] response in
            if let error = response.error {
                let alert = UIAlertController(title: "Sin conexión", message: error.localizedDescription, preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
                self?.present(alert, animated: true)
            }
            self?.myTableView.reloadData()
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
        cell.myLabel.text = item.name
        cell.myLabel.textColor = AppStyle.ink
        cell.myLabel.font = .systemFont(ofSize: 19, weight: .semibold)
        cell.myImage.contentMode = .scaleAspectFill
        cell.myImage.clipsToBounds = true
        cell.myImage.layer.cornerRadius = AppStyle.radius
        if let url = URL(string: item.image) {
            cell.myImage.af.setImage(withURL: url)
        }
        cell.backgroundColor = .white
        return cell
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 150 }
}
