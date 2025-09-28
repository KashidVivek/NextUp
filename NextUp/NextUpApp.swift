import SwiftUI

// MARK: - Debug View
struct DebugView: View {
    @EnvironmentObject var feedService: FeedService
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Debug Information")
                .font(.title)
                .padding()
            
            VStack(alignment: .leading, spacing: 10) {
                Text("Feed Service State:")
                    .font(.headline)
                Text("Articles loaded: \(feedService.articles.count)")
                Text("Is Loading: \(feedService.isLoading ? "Yes" : "No")")
                
                Divider()
                
                Text("Environment:")
                    .font(.headline)
                Text("iOS Version: \(UIDevice.current.systemVersion)")
                Text("Device: \(UIDevice.current.model)")
                
                Button("Print State") {
                    print("📱 Device: \(UIDevice.current.model)")
                    print("📱 iOS Version: \(UIDevice.current.systemVersion)")
                    print("📱 Screen Bounds: \(UIScreen.main.bounds)")
                    print("📱 Safe Area Insets: \(UIApplication.shared.windows.first?.safeAreaInsets ?? .zero)")
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(10)
            .padding()
            
            Spacer()
        }
        .onAppear {
            print("🔍 DebugView appeared")
            print("📱 Screen Bounds: \(UIScreen.main.bounds)")
            print("📱 Safe Area Insets: \(UIApplication.shared.windows.first?.safeAreaInsets ?? .zero)")
        }
    }
}

@main
struct NextUpApp: App {
    @StateObject private var feedService = FeedService()
    @Environment(\.scenePhase) private var scenePhase
    
    init() {
        // Enable debug logging
        print("🚀 NextUpApp initializing...")
        // Print documents directory for debugging
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        print("📁 Documents Directory: \(paths[0])")
        
        // Additional debug information
        print("📱 Device: \(UIDevice.current.model)")
        print("📱 iOS Version: \(UIDevice.current.systemVersion)")
    }
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                // Add a background color to ensure something is visible
                Color(.systemBackground)
                    .edgesIgnoringSafeArea(.all)
                
                MainTabView()
                    .environmentObject(feedService)
                    .tint(.blue) // Set the app's accent color
                    .onAppear {
                        print("✅ MainTabView appeared")
                    }
            }
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject private var feedService: FeedService
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationView {
                FeedView()
                    .navigationTitle("Feed")
                    .navigationBarTitleDisplayMode(.inline)
            }
            .tabItem {
                Label("Feed", systemImage: "newspaper")
            }
            .tag(0)
            .environmentObject(feedService)
            .onAppear { print("📰 FeedView appeared") }
            
            NavigationView {
                SavedView()
                    .navigationTitle("Saved")
                    .navigationBarTitleDisplayMode(.inline)
            }
            .tabItem {
                Label("Saved", systemImage: "bookmark")
            }
            .tag(1)
            .onAppear { print("🔖 SavedView appeared") }
                .environmentObject(feedService)
            
            NavigationView {
                SettingsView()
                    .navigationTitle("Settings")
                    .navigationBarTitleDisplayMode(.inline)
            }
            .tabItem {
                Label("Settings", systemImage: "gear")
            }
            .tag(2)
            .onAppear { print("⚙️ SettingsView appeared") }
            
            // Debug Tab - Only visible in DEBUG mode
            #if DEBUG
            NavigationView {
                DebugView()
                    .navigationTitle("Debug")
                    .navigationBarTitleDisplayMode(.inline)
            }
            .tabItem {
                Label("Debug", systemImage: "ladybug")
            }
            .tag(3)
            .onAppear { print("🐞 DebugView appeared") }
            #endif
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject private var feedService: FeedService
    @State private var lastUpdated: Date?
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Last Updated")
                        Spacer()
                        if let lastUpdated = lastUpdated {
                            Text(lastUpdated.formatted())
                                .foregroundColor(.secondary)
                        } else {
                            Text("Never")
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Section {
                    Button(action: refreshFeed) {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .padding(.trailing, 8)
                            }
                            Text("Refresh Now")
                        }
                    }
                    .disabled(isLoading)
                    
                    Button(role: .destructive) {
                        // Reset all saved and read states
                        // This would be implemented in the FeedService
                    } label: {
                        Text("Reset All Data")
                            .foregroundColor(.red)
                    }
                }
                
                Section("Feedback") {
                    Link("Rate on App Store", destination: URL(string: "https://apps.apple.com")!)
                    Link("Send Feedback", destination: URL(string: "mailto:feedback@example.com")!)
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                lastUpdated = feedService.lastUpdated
            }
        }
    }
    
    private func refreshFeed() {
        Task {
            isLoading = true
            await feedService.refreshArticles()
            lastUpdated = feedService.lastUpdated
            isLoading = false
        }
    }
}

// MARK: - Preview

struct NextUpApp_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView()
            .environmentObject(FeedService())
    }
}
