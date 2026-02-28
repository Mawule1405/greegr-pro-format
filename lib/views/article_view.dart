import 'package:flutter/material.dart';
import '../models/article.dart';
import '../services/article_service.dart';
import '../themes/app_colors.dart';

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

  // --- LOGIQUE DE DONNÉES ---

  void _refreshArticles() async {
    try {
      final data = _searchQuery.isEmpty
          ? await _articleService.fetchAll()
          : await _articleService.search(_searchQuery);
      if (mounted) setState(() => _articles = data);
    } catch (e) {
      debugPrint("Erreur rafraîchissement articles: $e");
    }
  }

  // --- COMPOSANT BOUTON D'ACTION ---

  Widget _buildIconButton({required IconData icon, required Color color, required VoidCallback onTap}) {
    return IconButton(
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, color: color, size: 20),
      onPressed: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      constraints: const BoxConstraints(),
    );
  }

  // --- DIALOGUES ---

  void _confirmDelete(Article article) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Supprimer"),
        content: Text("Supprimer l'article ${article.designation} ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Non")),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _articleService.delete(article.id);
              _refreshArticles();
            },
            child: const Text("Oui", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void showArticleForm({Article? article}) {
    final designationCtrl = TextEditingController(text: article?.designation);
    final prixCtrl = TextEditingController(text: article?.prixUnitaire.toString() ?? "");

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(article == null ? "Nouvel Article" : "Modifier Article"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: designationCtrl,
              decoration: const InputDecoration(labelText: "Désignation"),
            ),
            TextField(
              controller: prixCtrl,
              decoration: const InputDecoration(labelText: "Prix Unitaire"),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Annuler")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen),
            onPressed: () async {
              final designation = designationCtrl.text.trim();
              final prix = double.tryParse(prixCtrl.text.trim()) ?? 0.0;
              if (designation.isEmpty) return;

              await _articleService.save(Article(
                id: article?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                designation: designation,
                prixUnitaire: prix,
              ));
              if (mounted) {
                Navigator.pop(ctx);
                _refreshArticles();
              }
            },
            child: const Text("Enregistrer", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreen,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(25),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(15, 15, 15, 15),
            child: TextField(
              onChanged: (val) {
                _searchQuery = val;
                _refreshArticles();
              },
              decoration: InputDecoration(
                hintText: "Rechercher un article...",
                prefixIcon: const Icon(Icons.search, size: 20),
                fillColor: Colors.white,
                filled: true,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryGreen,
        onPressed: () => showArticleForm(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _articles.isEmpty
          ? const Center(child: Text("Aucun article disponible", style: TextStyle(color: Colors.grey)))
          : ListView.separated(
              itemCount: _articles.length,
              separatorBuilder: (context, index) => const Divider(height: 1, indent: 65, color: Color(0xFFF0F0F0)),
              itemBuilder: (context, index) {
                final art = _articles[index];
                return ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.primaryGreen.withOpacity(0.1),
                    child: const Icon(Icons.inventory_2_outlined, color: AppColors.primaryGreen, size: 18),
                  ),
                  title: Text(
                    art.designation,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  subtitle: Text(
                    "${art.prixUnitaire.toStringAsFixed(0)} FCFA",
                    style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildIconButton(
                        icon: Icons.edit_outlined,
                        color: Colors.blue,
                        onTap: () => showArticleForm(article: art),
                      ),
                      const SizedBox(width: 4),
                      _buildIconButton(
                        icon: Icons.delete_outline,
                        color: Colors.red,
                        onTap: () => _confirmDelete(art),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}