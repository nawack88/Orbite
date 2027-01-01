import SwiftUI
import UIKit
import WebKit

@main
struct OrbiteApp: App {
    var body: some Scene {
        WindowGroup {
            OrbiteVue()
                .ignoresSafeArea()
                .statusBarHidden()
                .persistentSystemOverlays(.hidden)
                .preferredColorScheme(.dark)
        }
    }
}

struct OrbiteVue: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Ecran { Ecran() }
    func updateUIViewController(_ ecran: Ecran, context: Context) {}
}

/// Sert les fichiers de l'application depuis une adresse fixe, pour que les données locales restent attachées à Orbite.
final class Fichiers: NSObject, WKURLSchemeHandler {
    func webView(_ vue: WKWebView, start tache: WKURLSchemeTask) {
        guard let url = tache.request.url,
              let fichier = Bundle.main.url(forResource: "index", withExtension: "html"),
              url.path == "/" || url.path == "/index.html",
              let donnees = try? Data(contentsOf: fichier),
              let reponse = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                                            headerFields: ["Content-Type": "text/html; charset=utf-8", "Content-Length": "\(donnees.count)"])
        else { tache.didFailWithError(URLError(.fileDoesNotExist)); return }
        tache.didReceive(reponse)
        tache.didReceive(donnees)
        tache.didFinish()
    }
    func webView(_ vue: WKWebView, stop tache: WKURLSchemeTask) {}
}

/// Copie de secours des données, dans le dossier privé de l'application.
enum Coffre {
    private static var adresse: URL {
        let dossier = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dossier, withIntermediateDirectories: true)
        return dossier.appendingPathComponent("orbite.json")
    }
    static func lire() -> String {
        guard let d = try? Data(contentsOf: adresse), (try? JSONSerialization.jsonObject(with: d)) is [String: String] else { return "{}" }
        return String(decoding: d, as: UTF8.self)
    }
    static func ecrire(_ texte: String) {
        try? Data(texte.utf8).write(to: adresse, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }
}

/// Évite que la page garde l'écran en mémoire.
final class Relais: NSObject, WKScriptMessageHandler {
    weak var ecran: Ecran?
    func userContentController(_ c: WKUserContentController, didReceive message: WKScriptMessage) { ecran?.recevoir(message) }
}

final class Ecran: UIViewController, WKUIDelegate, WKNavigationDelegate {
    private var page: WKWebView!
    private let accueil = URL(string: "orbite://app/")!

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .bottom }

    override func viewDidLoad() {
        super.viewDidLoad()
        let fond = UIColor(red: 0.02, green: 0.047, blue: 0.082, alpha: 1)
        view.backgroundColor = fond
        let reglages = WKWebViewConfiguration()
        reglages.setURLSchemeHandler(Fichiers(), forURLScheme: "orbite")
        let relais = Relais()
        relais.ecran = self
        reglages.userContentController.add(relais, name: "orbite")
        // Les données reviennent avant l'ouverture de la page si iOS les a effacées.
        let retour = """
        window.orbiteIOS=true;
        try{if(!localStorage.length){const d=\(Coffre.lire());for(const k in d)localStorage.setItem(k,d[k])}}catch(e){}
        """
        reglages.userContentController.addUserScript(WKUserScript(source: retour, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        page = WKWebView(frame: view.bounds, configuration: reglages)
        page.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        page.isOpaque = false
        page.backgroundColor = fond
        page.scrollView.backgroundColor = fond
        page.scrollView.contentInsetAdjustmentBehavior = .never
        page.scrollView.bounces = false
        page.uiDelegate = self
        page.navigationDelegate = self
        view.addSubview(page)
        page.load(URLRequest(url: accueil))
    }

    func recevoir(_ message: WKScriptMessage) {
        guard let m = message.body as? [String: String], let texte = m["texte"] else { return }
        switch m["action"] {
        case "garder": Coffre.ecrire(texte)
        case "copier": UIPasteboard.general.string = texte
        case "fichier":
            if let d = Data(base64Encoded: texte) { partager(d, nom: m["nom"] ?? "pub.png") }
        case "partager": partager(Data(texte.utf8), nom: m["nom"] ?? "Orbite.json")
        default: break
        }
    }

    private func partager(_ donnees: Data, nom brut: String) {
        let nom = brut.replacingOccurrences(of: "/", with: "-")
        let fichier = FileManager.default.temporaryDirectory.appendingPathComponent(nom)
        guard (try? donnees.write(to: fichier)) != nil else { return }
        let feuille = UIActivityViewController(activityItems: [fichier], applicationActivities: nil)
        feuille.popoverPresentationController?.sourceView = view
        feuille.popoverPresentationController?.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1)
        present(feuille, animated: true)
    }

    // MARK: Liens
    func webView(_ vue: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping @MainActor @Sendable (WKNavigationActionPolicy) -> Void) {
        guard let url = action.request.url else { return decisionHandler(.cancel) }
        if url.scheme == "orbite" || url.scheme == "about" || url.scheme == "blob" { return decisionHandler(.allow) }
        if ["https", "http", "mailto", "tel"].contains(url.scheme ?? "") { UIApplication.shared.open(url) }
        decisionHandler(.cancel)
    }
    func webView(_ vue: WKWebView, createWebViewWith c: WKWebViewConfiguration, for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = action.request.url, ["https", "http"].contains(url.scheme ?? "") { UIApplication.shared.open(url) }
        return nil
    }
    func webViewWebContentProcessDidTerminate(_ vue: WKWebView) { vue.load(URLRequest(url: accueil)) }

    // MARK: Messages de la page
    func webView(_ vue: WKWebView, runJavaScriptAlertPanelWithMessage texte: String, initiatedByFrame f: WKFrameInfo, completionHandler: @escaping @MainActor @Sendable () -> Void) {
        let a = UIAlertController(title: nil, message: texte, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
        montrer(a) { completionHandler() }
    }
    func webView(_ vue: WKWebView, runJavaScriptConfirmPanelWithMessage texte: String, initiatedByFrame f: WKFrameInfo, completionHandler: @escaping @MainActor @Sendable (Bool) -> Void) {
        let a = UIAlertController(title: nil, message: texte, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "Annuler", style: .cancel) { _ in completionHandler(false) })
        a.addAction(UIAlertAction(title: "Confirmer", style: .default) { _ in completionHandler(true) })
        montrer(a) { completionHandler(false) }
    }
    private func montrer(_ a: UIAlertController, sinon: () -> Void) {
        if presentedViewController == nil, view.window != nil { present(a, animated: true) } else { sinon() }
    }

    #if DEBUG
    func webView(_ vue: WKWebView, didFinish n: WKNavigation!) {
        let essai = UserDefaults.standard.string(forKey: "essai") ?? ""
        guard !essai.isEmpty else { return }
        vue.evaluateJavaScript(essai) { _, e in print("ESSAI", e?.localizedDescription ?? "ok") }
    }
    #endif
}
