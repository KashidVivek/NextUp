import Foundation

struct Article: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let source: String
    let url: URL
    let publishDate: Date
    let category: Category
    var isRead: Bool = false
    var isSaved: Bool = false
    var readTime: Int // in minutes
    
    enum Category: String, CaseIterable, Codable {
        case softwareDevelopment = "Software Development"
        case productDevelopment = "Product Development"
        case design = "Design & UX"
        case business = "Business & Entrepreneurship"
        
        var iconName: String {
            switch self {
            case .softwareDevelopment: return "chevron.left.forwardslash.chevron.right"
            case .productDevelopment: return "cube"
            case .design: return "paintpalette"
            case .business: return "briefcase"
            }
        }
    }
    
    init(id: String = UUID().uuidString, 
         title: String, 
         source: String, 
         url: URL, 
         publishDate: Date = Date(), 
         category: Category, 
         isRead: Bool = false, 
         isSaved: Bool = false, 
         readTime: Int) {
        self.id = id
        self.title = title
        self.source = source
        self.url = url
        self.publishDate = publishDate
        self.category = category
        self.isRead = isRead
        self.isSaved = isSaved
        self.readTime = readTime
    }
    
    // Helper to format date
    var formattedDate: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: publishDate, relativeTo: Date())
    }
}
