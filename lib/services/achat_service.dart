import '../models/achat.dart';
import '../repositories/achat_repository.dart';

class AchatService {
  final AchatRepository _repository = AchatRepository();

  // --- SAUVEGARDE ---
  Future<void> sauvegarderAchats(List<Achat> achats) async {
    if (achats.isEmpty) return;
    
    // On délègue la transaction au repository
    String facId = achats.first.factureId;
    await _repository.replaceAchats(facId, achats);
    
    print("${achats.length} lignes d'achats traitées.");
  }

  // --- RÉCUPÉRATION ---
  Future<List<Achat>> chargerAchatsParFacture(String factureId) async {
    return await _repository.getByFactureId(factureId);
  }

  // --- CALCULS (Logique pure) ---
  double calculerTotalAchats(List<Achat> liste) {
    return liste.fold(0, (sum, item) => sum + item.totalLigne);
  }

  // --- SUPPRESSION ---
  Future<void> nettoyerAchats(String factureId) async {
    await _repository.deleteByFactureId(factureId);
  }

 // Dans achat_service.dart

Future<List<Achat>> getAchatsByFacture(String factureId) async {
  // On appelle simplement le repository
  return await _repository.getByFactureId(factureId);
}

  // Dans achat_service.dart

Future<void> sauvegarderPlusieurs(List<Achat> nouveauxAchats) async {
  if (nouveauxAchats.isEmpty) return;

  // On récupère l'ID de la facture depuis le premier élément
  final String factureId = nouveauxAchats.first.factureId;

  try {
    // On délègue l'opération atomique au repository
    await _repository.replaceAchats(factureId, nouveauxAchats);
  
  } catch (e) {
    
    rethrow; // On renvoie l'erreur pour que l'UI puisse l'afficher si besoin
  }
}
}