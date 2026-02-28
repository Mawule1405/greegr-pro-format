import '../models/article.dart';
import '../repositories/article_repository.dart';

class ArticleService {
  final ArticleRepository _repository = ArticleRepository();

  // --- RÉCUPÉRATION ---
  Future<List<Article>> fetchAll() async {
    return await _repository.getAll();
  }

  // --- SAUVEGARDE AVEC VALIDATION ---
  Future<void> save(Article article) async {
    // 1. Validation : Doublon de nom
    final existing = await _repository.getByName(article.designation, article.id);
    
    if (existing != null) {
      throw Exception("Un article portant le nom '${article.designation}' existe déjà.");
    }

    // 2. Enregistrement
    await _repository.insertOrUpdate(article);
  }

  // --- SUPPRESSION AVEC VÉRIFICATION D'USAGE ---
  Future<bool> delete(String id) async {
    // 1. Vérifier si l'article est lié à une facture (table achats)
    bool isUsed = await _repository.isArticleUsed(id);

    if (isUsed) {
      print("Échec suppression : l'article est utilisé dans des factures.");
      return false; // Refus de suppression
    }

    // 2. Suppression effective
    int count = await _repository.deleteById(id);
    return count > 0;
  }

  // --- RECHERCHE ---
  Future<List<Article>> search(String query) async {
    if (query.isEmpty) return await fetchAll();
    return await _repository.searchByDesignation(query);
  }
}