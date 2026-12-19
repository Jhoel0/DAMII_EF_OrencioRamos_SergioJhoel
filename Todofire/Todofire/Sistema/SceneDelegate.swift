import UIKit

// Con el SDK de iOS 27 UIKit exige el ciclo de vida UIScene para lanzar la app.
// La ventana y el Storyboard Main se crean desde UIApplicationSceneManifest (Info.plist);
// FirebaseApp.configure() sigue en AppDelegate.
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
}
