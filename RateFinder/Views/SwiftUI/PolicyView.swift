import SwiftUI
import WebKit

struct PolicyView: View {
    var body: some View {
        LocalHTMLView(resource: "terms", extension: "html")
            .padding(.horizontal, 10)
            .background(RFColor.white)
    }
}

private struct LocalHTMLView: UIViewRepresentable {
    let resource: String
    let `extension`: String

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.backgroundColor = .clear
        webView.isOpaque = true
        webView.layer.cornerRadius = 15
        webView.clipsToBounds = true
        if let url = Bundle.main.url(forResource: resource, withExtension: `extension`) {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) { }
}
