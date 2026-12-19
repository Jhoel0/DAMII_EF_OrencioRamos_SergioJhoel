import Foundation
struct CatalogItem {
    let name: String
    let image: String
}
enum SampleCatalog {
    static let items: [CatalogItem] = [
        CatalogItem(name: "Mar", image: "https://picsum.photos/id/42/400/400"),
        CatalogItem(name: "Nubes", image: "https://picsum.photos/id/43/400/400"),
        CatalogItem(name: "Paisaje", image: "https://picsum.photos/id/44/400/400"),
        CatalogItem(name: "Noche", image: "https://picsum.photos/id/45/400/400")
    ]
}
