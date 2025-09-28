import SwiftUI

struct SavedView: View {
    @StateObject private var viewModel = SavedViewModel()
    
    var body: some View {
        NavigationView {
            Group {
                if viewModel.savedArticles.isEmpty {
                    if #available(iOS 17.0, *) {
                        ContentUnavailableView(
                            "No Saved Articles",
                            systemImage: "bookmark",
                            description: Text("Save articles to read them later")
                        )
                    } else {
                        VStack(spacing: 16) {
                            Image(systemName: "bookmark")
                                .font(.system(size: 48))
                                .foregroundColor(.secondary)
                            Text("No Saved Articles")
                                .font(.headline)
                            Text("Save articles to read them later")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(.systemGroupedBackground))
                    }
                } else {
                    List {
                        ForEach(viewModel.savedArticles) { article in
                            ArticleRow(article: article) {
                                viewModel.toggleSave(for: article.id)
                            }
                            .onTapGesture {
                                viewModel.selectArticle(article)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    viewModel.toggleSave(for: article.id)
                                } label: {
                                    Label("Remove", systemImage: "bookmark.slash")
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Saved")
            .sheet(item: $viewModel.selectedArticle) { article in
                ReaderView(article: article) {
                    viewModel.markAsRead(article.id)
                }
            }
        }
        .onAppear {
            viewModel.loadSavedArticles()
        }
    }
}

// MARK: - ViewModel

@MainActor
class SavedViewModel: ObservableObject {
    @Published private(set) var savedArticles: [Article] = []
    @Published var selectedArticle: Article?
    
    private let feedService = FeedService()
    
    init() {
        // Subscribe to feed service updates
        Task {
            for await _ in feedService.$articles.values {
                loadSavedArticles()
            }
        }
    }
    
    func loadSavedArticles() {
        savedArticles = feedService.articles.filter { $0.isSaved }
            .sorted { $0.publishDate > $1.publishDate }
    }
    
    func toggleSave(for articleId: String) {
        feedService.toggleSave(for: articleId)
        loadSavedArticles()
    }
    
    func markAsRead(_ articleId: String) {
        feedService.markAsRead(articleId)
    }
    
    func selectArticle(_ article: Article) {
        selectedArticle = article
    }
}

// MARK: - Preview

struct SavedView_Previews: PreviewProvider {
    static var previews: some View {
        SavedView()
    }
}
