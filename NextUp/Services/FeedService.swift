import Foundation
import FeedKit

@MainActor
class FeedService: ObservableObject {
    @Published private(set) var articles: [Article] = []
    @Published private(set) var isLoading = false
    @Published private(set) var lastUpdated: Date?
    
    private let userDefaults = UserDefaults.standard
    private let lastUpdatedKey = "lastUpdated"
    private let articlesKey = "cachedArticles"
    private let oneDay: TimeInterval = 24 * 60 * 60
    
    // Sample curated feeds - these would be replaced with actual RSS feeds
    private let feedURLs: [Article.Category: [String]] = [
        .softwareDevelopment: [
            "https://swift.org/feed/",
            "https://developer.apple.com/news/rss/news.rss"
        ],
        .productDevelopment: [
            "https://www.mindtheproduct.com/feed/"
        ],
        .design: [
            "https://www.smashingmagazine.com/feed/"
        ],
        .business: [
            "https://www.entrepreneur.com/starting-a-business.rss"
        ]
    ]
    
    init() {
        loadCachedArticles()
    }
    
    func fetchArticlesIfNeeded() async {
        // Only fetch if it's been more than 24 hours since last update
        if let lastUpdated = lastUpdated, Date().timeIntervalSince(lastUpdated) < oneDay {
            return
        }
        
        await fetchArticles()
    }
    
    func refreshArticles() async {
        await fetchArticles()
    }
    
    private func fetchArticles() async {
        guard !isLoading else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        var newArticles: [Article] = []
        
        // Fetch all feeds concurrently
        await withTaskGroup(of: [Article].self) { group in
            for (category, urls) in feedURLs {
                for urlString in urls {
                    guard let url = URL(string: urlString) else { continue }
                    
                    group.addTask {
                        await self.fetchFeed(from: url, category: category)
                    }
                }
            }
            
            for await articles in group {
                newArticles.append(contentsOf: articles)
            }
        }
        
        // Sort by date, newest first
        newArticles.sort { $0.publishDate > $1.publishDate }
        
        // Preserve read/saved states
        let updatedArticles = mergeWithExistingArticles(newArticles: newArticles)
        
        // Update state
        articles = updatedArticles
        lastUpdated = Date()
        
        // Cache the results
        saveArticlesToCache(updatedArticles)
    }
    
    private func fetchFeed(from url: URL, category: Article.Category) async -> [Article] {
        do {
            let parser = FeedParser(URL: url)
            let result = await withCheckedContinuation { continuation in
                parser.parseAsync(queue: DispatchQueue.global(qos: .userInitiated)) { result in
                    continuation.resume(returning: result)
                }
            }
            
            switch result {
            case .success(let feed):
                return processFeedItems(feed: feed, category: category)
            case .failure(let error):
                print("Error parsing feed \(url.absoluteString): \(error.localizedDescription)")
                return []
            }
        }
    }
    
    private func processFeedItems(feed: Feed, category: Article.Category) -> [Article] {
        var articles: [Article] = []
        
        // Handle different feed types
        switch feed {
        case let .atom(feed):
            articles = feed.entries?.compactMap { entry in
                guard let title = entry.title, 
                      let urlString = entry.links?.first?.attributes?.href,
                      let url = URL(string: urlString) else {
                    return nil
                }
                
                let readTime = Int.random(in: 3...15) // Simple estimation
                return Article(
                    title: title,
                    source: feed.title ?? "Unknown Source",
                    url: url,
                    publishDate: entry.published ?? entry.updated ?? Date(),
                    category: category,
                    readTime: readTime
                )
            } ?? []
            
        case let .rss(feed):
            articles = feed.items?.compactMap { item in
                guard let title = item.title, 
                      let urlString = item.link,
                      let url = URL(string: urlString) else {
                    return nil
                }
                
                let readTime = Int.random(in: 3...15) // Simple estimation
                return Article(
                    title: title,
                    source: feed.title ?? "Unknown Source",
                    url: url,
                    publishDate: item.pubDate ?? Date(),
                    category: category,
                    readTime: readTime
                )
            } ?? []
            
        case let .json(feed):
            articles = feed.items?.compactMap { item in
                guard let title = item.title, 
                      let urlString = item.url,
                      let url = URL(string: urlString) else {
                    return nil
                }
                
                let readTime = Int.random(in: 3...15) // Simple estimation
                return Article(
                    title: title,
                    source: feed.title ?? "Unknown Source",
                    url: url,
                    publishDate: item.datePublished ?? Date(),
                    category: category,
                    readTime: readTime
                )
            } ?? []
        }
        
        return articles
    }
    
    // MARK: - Article State Management
    
    func toggleSave(for articleId: String) {
        if let index = articles.firstIndex(where: { $0.id == articleId }) {
            articles[index].isSaved.toggle()
            saveArticlesToCache(articles)
        }
    }
    
    func markAsRead(_ articleId: String) {
        if let index = articles.firstIndex(where: { $0.id == articleId }) {
            articles[index].isRead = true
            saveArticlesToCache(articles)
        }
    }
    
    // MARK: - Caching
    
    private func loadCachedArticles() {
        if let lastUpdated = userDefaults.object(forKey: lastUpdatedKey) as? Date {
            self.lastUpdated = lastUpdated
        }
        
        if let data = userDefaults.data(forKey: articlesKey) {
            do {
                let decoder = JSONDecoder()
                articles = try decoder.decode([Article].self, from: data)
            } catch {
                print("Error decoding cached articles: \(error)")
            }
        }
    }
    
    private func saveArticlesToCache(_ articles: [Article]) {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(articles)
            userDefaults.set(data, forKey: articlesKey)
            userDefaults.set(Date(), forKey: lastUpdatedKey)
        } catch {
            print("Error encoding articles for cache: \(error)")
        }
    }
    
    private func mergeWithExistingArticles(newArticles: [Article]) -> [Article] {
        var mergedArticles = newArticles
        let existingArticles = articles
        
        // Preserve read/saved states from existing articles
        for (index, article) in mergedArticles.enumerated() {
            if let existingArticle = existingArticles.first(where: { $0.url == article.url }) {
                mergedArticles[index].isRead = existingArticle.isRead
                mergedArticles[index].isSaved = existingArticle.isSaved
            }
        }
        
        return mergedArticles
    }
}
