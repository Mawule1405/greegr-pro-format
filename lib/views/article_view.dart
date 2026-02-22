import 'package:flutter/material.dart';
import '../models/article.dart';
import '../services/article_service.dart';
import '../themes/app_colors.dart'; // Import de ta classe centralisée

class ArticleView extends StatefulWidget {
  const ArticleView({super.key});

  @override
  ArticleViewState createState() => ArticleViewState();
}

class ArticleViewState extends State<ArticleView> {
  final ArticleService _articleService = ArticleService();
  List<Article> _articles = [];
  String _searchQuery = "";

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
                prefixIcon: Icon(Icons.inventory, color: AppColors.primaryGreen), // Changé en primaryGreen ou geegrGold selon ta classe
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: prixCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Prix Unitaire",
                prefixIcon: Icon(Icons.payments, color: AppColors.primaryGreen), // Utilisation AppColors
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
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen), // Utilisation AppColors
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
      appBar: AppBar(
        backgroundColor: AppColors.textDark, // Utilisation de textDark (ex geegrGrey)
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
                fillColor: AppColors.surface, // Utilisation de surface (blanc)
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
                      backgroundColor: AppColors.textDark, // Utilisation AppColors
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