import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => NewsProvider(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: false,
      ),
      home: HomeScreen(),
    );
  }
}

// ================= MODEL =================
class Article {
  final int id;
  final String title;
  final String body;
  final String image;
  final String date;

  Article({
    required this.id,
    required this.title,
    required this.body,
    required this.image,
    required this.date,
  });
}

// ================= PROVIDER =================
class NewsProvider extends ChangeNotifier {
  List<Article> articles = [];
  List<Article> favorites = [];
  bool isLoading = false;
  String error = '';
  String searchQuery = '';

  Future<void> fetchArticles() async {
    try {
      isLoading = true;
      error = '';
      notifyListeners();

      await Future.delayed(Duration(seconds: 2));

      articles = List.generate(10, (i) {
        List titles = [
          "AI đang thay đổi thế giới",
          "Giá vàng hôm nay tăng mạnh",
          "Du lịch Đà Nẵng bùng nổ",
          "Việt Nam thắng lớn bóng đá",
          "iPhone mới ra mắt",
        ];

        List bodies = [
          "AI được ứng dụng rộng rãi trong nhiều lĩnh vực.",
          "Giá vàng tăng mạnh do biến động thị trường.",
          "Đà Nẵng thu hút nhiều khách du lịch.",
          "Đội tuyển Việt Nam chiến thắng ấn tượng.",
          "Apple ra mắt iPhone mới với nhiều cải tiến.",
        ];

        return Article(
          id: i,
          title: titles[i % titles.length],
          body: bodies[i % bodies.length],
          image: "https://picsum.photos/400/200?random=$i",
          date: "2026-04-${10 + i}",
        );
      });
    } catch (e) {
      error = "Không có kết nối mạng hoặc API lỗi";
    }

    isLoading = false;
    notifyListeners();
  }

  void toggleFavorite(Article article) {
    if (favorites.contains(article)) {
      favorites.remove(article);
    } else {
      favorites.add(article);
    }
    notifyListeners();
  }

  void setSearch(String value) {
    searchQuery = value;
    notifyListeners();
  }

  List<Article> get filteredArticles {
    if (searchQuery.isEmpty) return articles;
    return articles
        .where((a) =>
        a.title.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();
  }
}

// ================= HOME =================
class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
            () => context.read<NewsProvider>().fetchArticles());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NewsProvider>();

    // SnackBar lỗi
    if (provider.error.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.error)),
        );
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Tin tức"),
        actions: [
          IconButton(
            icon: Icon(Icons.favorite),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => FavoriteScreen()),
              );
            },
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(10),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Tìm kiếm...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: provider.setSearch,
            ),
          ),
          Expanded(
            child: provider.isLoading
                ? Center(child: CircularProgressIndicator())
                : _buildContent(provider),
          )
        ],
      ),
    );
  }

  Widget _buildContent(NewsProvider provider) {
    if (provider.error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, color: Colors.red, size: 50),
            SizedBox(height: 10),
            Text(provider.error),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: provider.fetchArticles,
              child: Text("Thử lại"),
            )
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: provider.filteredArticles.length,
      itemBuilder: (_, i) {
        final article = provider.filteredArticles[i];
        return Card(
          margin: EdgeInsets.all(10),
          child: ListTile(
            leading: Image.network(
              article.image,
              width: 60,
              fit: BoxFit.cover,
            ),
            title: Text(article.title),
            subtitle: Text(article.body, maxLines: 2),
            trailing: Icon(
              provider.favorites.contains(article)
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: Colors.red,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailScreen(article),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ================= DETAIL =================
class DetailScreen extends StatelessWidget {
  final Article article;

  DetailScreen(this.article);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NewsProvider>();
    final isFav = provider.favorites.contains(article);

    return Scaffold(
      appBar: AppBar(title: Text("Chi tiết")),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.network(article.image),
            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(article.title,
                      style:
                      TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Text(article.body),
                  SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () =>
                        provider.toggleFavorite(article),
                    icon: Icon(isFav
                        ? Icons.favorite
                        : Icons.favorite_border),
                    label: Text(isFav ? "Bỏ thích" : "Yêu thích"),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ================= FAVORITE =================
class FavoriteScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final favorites =
        context.watch<NewsProvider>().favorites;

    return Scaffold(
      appBar: AppBar(title: Text("Yêu thích")),
      body: favorites.isEmpty
          ? Center(child: Text("Chưa có bài nào"))
          : ListView.builder(
        itemCount: favorites.length,
        itemBuilder: (_, i) {
          final article = favorites[i];

          return Card(
            margin: EdgeInsets.all(10),
            child: ListTile(
              leading: Image.network(
                article.image,
                width: 60,
                fit: BoxFit.cover,
              ),
              title: Text(article.title),
              subtitle: Text(
                article.body,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Icon(Icons.arrow_forward),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        DetailScreen(article),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}