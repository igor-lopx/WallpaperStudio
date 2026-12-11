import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Home", systemImage: "house.fill") }
            BrowseView()
                .tabItem { Label("Explorar", systemImage: "magnifyingglass") }
            CreateView()
                .tabItem { Label("Criar", systemImage: "plus.circle.fill") }
            FavoritesView()
                .tabItem { Label("Favoritos", systemImage: "heart.fill") }
            ProfileView()
                .tabItem { Label("Perfil", systemImage: "person.fill") }
        }
    }
}
EOF
echo done