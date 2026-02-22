import 'package:flutter/material.dart';
import '../models/article.dart';
import '../services/article_service.dart';

class ArticleView extends StatefulWidget {
  const ArticleView({super.key});

  @override
  ArticleViewState createState() => ArticleViewState();
}

class ArticleViewState extends State<ArticleView> {
  final ArticleService _articleService = ArticleService();
  List<Article> _articles = [];
  String _searchQuery = "";

  // Couleurs identiques à ClientView pour la cohérence
  static const Color geegrGold = Color(0xFFE2B04E);
  static const Color geegrGrey = Color(0xFF6F767D);

  @override
  void initState() {
    super.initState();
    _refreshArticles();
  }

  void _refreshArticles() async {
    final data = _searchQuery.isEmpty
        ? await _articleService.fetchAll()
        : await _articleService.search(_searchQuery);
    if (mounted) setState(() => _articles = data);
  }

  // Cette méthode sera appelée par le bouton flottant de HomeScreen
  void showArticleForm({Article? article}) {
    final designationCtrl = TextEditingController(text: article?.designation);
    final prixCtrl =
        TextEditingController(text: article?.prixUnitaire.toString() ?? "");

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(article == null ? "Nouvel Article" : "Modifier Article"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: designationCtrl,
              decoration: const InputDecoration(
                labelText: "Désignation",
                prefixIcon: Icon(Icons.inventory, color: geegrGold),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: prixCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Prix Unitaire",
                prefixIcon: Icon(Icons.payments, color: geegrGold),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child:
                  const Text("Annuler", style: TextStyle(color: Colors.red))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: geegrGold),
            onPressed: () async {
              final designation = designationCtrl.text.trim();
              final prix = double.tryParse(prixCtrl.text.trim()) ?? 0.0;
              if (designation.isEmpty) return;

              await _articleService.save(Article(
                id: article?.id ??
                    DateTime.now().millisecondsSinceEpoch.toString(),
                designation: designation,
                prixUnitaire: prix,
              ));
              if (mounted) {
                Navigator.pop(ctx);
                _refreshArticles();
              }
            },
            child: const Text("Enregistrer",
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(Article article) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmation"),
        content: Text("Supprimer l'article : ${article.designation} ?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Annuler")),
          TextButton(
            onPressed: () async {
              await _articleService.delete(article.id);
              Navigator.pop(ctx);
              _refreshArticles();
            },
            child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- ZONE DE RECHERCHE IDENTIQUE À CLIENTVIEW ---
      appBar: AppBar(
        backgroundColor: geegrGrey,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(30),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              onChanged: (val) {
                _searchQuery = val;
                _refreshArticles();
              },
              decoration: InputDecoration(
                hintText: "Rechercher...",
                fillColor: Colors.white,
                filled: true,
                prefixIcon: const Icon(Icons.search),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ),
      ),
      body: _articles.isEmpty
          ? const Center(
              child: Text("Aucun article trouvé",
                  style: TextStyle(color: Colors.grey)))
          : ListView.separated(
              padding: const EdgeInsets.all(10),
              itemCount: _articles.length,
              separatorBuilder: (ctx, i) => const SizedBox(),
              itemBuilder: (ctx, i) {
                final art = _articles[i];
                return Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: geegrGrey,
                      child: Icon(Icons.shopping_bag,
                          color: Colors.white, size: 20),
                    ),
                    title: Text(art.designation,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle:
                        Text("${art.prixUnitaire.toStringAsFixed(0)} FCFA"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => showArticleForm(article: art),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _confirmDelete(art),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
