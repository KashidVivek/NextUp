import Foundation

@MainActor
class FeedViewModel: ObservableObject {
    @Published private(set) var articles: [Article] = []
    @Published private(set) var isLoading = false
    @Published private(set) var lastUpdated: Date?
    @Published var selectedArticle: Article? {
        didSet {
            if let article = selectedArticle, !article.isRead {
                markAsRead(article.id)
            }
        }
    }
    
    private let feedService = FeedService()
    
    init() {
        // Subscribe to feed service updates
        Task {
            for await _ in feedService.$articles.values {
                self.articles = feedService.articles
            }
        }
        
        Task {
            for await _ in feedService.$isLoading.values {
                self.isLoading = feedService.isLoading
            }
        }
        
        Task {
            for await _ in feedService.$lastUpdated.values {
                self.lastUpdated = feedService.lastUpdated
            }
        }
    }
    
    func filteredArticles(for category: Article.Category) -> [Article] {
        return articles.filter { $0.category == category }
    }
    
    func fetchArticlesIfNeeded() async {
        await feedService.fetchArticlesIfNeeded()
    }
    
    func refreshArticles() async {
        await feedService.refreshArticles()
    }
    
    func toggleSave(for articleId: String) {
        feedService.toggleSave(for: articleId)
    }
    
    func markAsRead(_ articleId: String) {
        feedService.markAsRead(articleId)
    }
    
    func selectArticle(_ article: Article) {
        selectedArticle = article
    }
}
