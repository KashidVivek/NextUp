import SwiftUI
import WebKit
import UIKit

struct ReaderView: View {
    let article: Article
    let onRead: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var showWebView = false
    @State private var showShareSheet = false
    @State private var isBookmarked = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if showWebView {
                    WebView(url: article.url)
                } else {
                    ProgressView("Loading article...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle(article.source)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Label("Close", systemImage: "xmark")
                    }
                }
                
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button {
                        isBookmarked.toggle()
                        onRead()
                    } label: {
                        Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                    }
                    
                    Button {
                        showShareSheet = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
            .onAppear {
                isBookmarked = article.isSaved
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    showWebView = true
                    onRead()
                }
            }
            .sheet(isPresented: $showShareSheet) {
                ShareSheet(activityItems: [article.url])
            }
        }
    }
}

private struct WebView: UIViewRepresentable {
    let url: URL
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        let request = URLRequest(url: url)
        webView.load(request)
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        // Add any navigation delegate methods here if needed
    }
}

private struct ShareSheet: UIViewControllerRepresentable {
    var activityItems: [Any]
    var applicationActivities: [UIActivity]? = nil
    @Environment(\.presentationMode) private var presentationMode
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: applicationActivities
        )
        controller.completionWithItemsHandler = { (_, _, _, _) in
            self.presentationMode.wrappedValue.dismiss()
        }
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Preview

struct ReaderView_Previews: PreviewProvider {
    static var previews: some View {
        let article = Article(
            title: "Sample Article",
            source: "Example.com",
            url: URL(string: "https://example.com")!,
            category: .softwareDevelopment,
            readTime: 5
        )
        
        ReaderView(article: article) {}
    }
}
