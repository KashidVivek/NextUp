import SwiftUI

struct FeedView: View {
    @StateObject private var viewModel = FeedViewModel()
    @State private var selectedCategory: Article.Category = .softwareDevelopment
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Category Picker
                Picker("Category", selection: $selectedCategory) {
                    ForEach(Article.Category.allCases, id: \.self) { category in
                        Label(category.rawValue, systemImage: category.iconName)
                            .tag(category)
                    }
                }
                .pickerStyle(.segmented)
                .padding()
                
                // Articles List
                List {
                    if viewModel.isLoading && viewModel.articles.isEmpty {
                        ProgressView("Loading articles...")
                            .frame(maxWidth: .infinity, alignment: .center)
                    } else if viewModel.filteredArticles(for: selectedCategory).isEmpty {
                        if #available(iOS 17.0, *) {
                            ContentUnavailableView(
                                "No Articles",
                                systemImage: "newspaper",
                                description: Text("No articles found for this category.")
                            )
                        } else {
                            VStack(spacing: 16) {
                                Image(systemName: "newspaper")
                                    .font(.system(size: 48))
                                    .foregroundColor(.secondary)
                                Text("No Articles")
                                    .font(.headline)
                                Text("No articles found for this category.")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(Color(.systemGroupedBackground))
                        }
                    } else {
                        ForEach(viewModel.filteredArticles(for: selectedCategory)) { article in
                            ArticleRow(article: article) {
                                viewModel.toggleSave(for: article.id)
                            }
                            .onTapGesture {
                                viewModel.selectArticle(article)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button {
                                    viewModel.toggleSave(for: article.id)
                                } label: {
                                    Label(
                                        article.isSaved ? "Unsave" : "Save",
                                        systemImage: article.isSaved ? "bookmark.slash" : "bookmark"
                                    )
                                }
                                .tint(article.isSaved ? .gray : .accentColor)
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .refreshable {
                    await viewModel.refreshArticles()
                }
            }
            .navigationTitle("NextUp")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if let lastUpdated = viewModel.lastUpdated, !viewModel.isLoading {
                        Text("Updated \(lastUpdated, style: .relative) ago")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .sheet(item: $viewModel.selectedArticle) { article in
                ReaderView(article: article) {
                    viewModel.markAsRead(article.id)
                }
            }
        }
        .task {
            await viewModel.fetchArticlesIfNeeded()
        }
    }
}

struct ArticleRow: View {
    let article: Article
    let onBookmark: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(article.title)
                        .font(.headline)
                        .lineLimit(3)
                        .foregroundColor(article.isRead ? .secondary : .primary)
                    
                    HStack {
                        Text(article.source)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text("•")
                            .foregroundColor(.secondary)
                        
                        Text("\(article.readTime) min read")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Text(article.formattedDate)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(action: onBookmark) {
                    Image(systemName: article.isSaved ? "bookmark.fill" : "bookmark")
                        .foregroundColor(article.isSaved ? .accentColor : .secondary)
                }
                .buttonStyle(.plain)
            }
            
            if !article.isRead {
                Circle()
                    .fill(Color.accentColor)
                    .frame(width: 8, height: 8)
                    .offset(y: -8)
            }
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}

// MARK: - Preview

struct FeedView_Previews: PreviewProvider {
    static var previews: some View {
        FeedView()
    }
}
