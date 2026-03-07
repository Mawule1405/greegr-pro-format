import 'package:flutter/foundation.dart';
import '../models/facture.dart';
import '../repositories/facture_repository.dart';

class FactureService {
  final FactureRepository _repository = FactureRepository();

  // --- RÉCUPÉRATION ---

  Future<List<Facture>> fetchAll() async {
    return await _repository.getAll();
  }

  Future<List<Facture>> filterByPeriod(int year, {int? month}) async {
    final all = await fetchAll();
    return all.where((fac) {
      final matchesYear = fac.date.year == year;
      final matchesMonth = month == null || fac.date.month == month;
      return matchesYear && matchesMonth;
    }).toList();
  }

  // --- ACTIONS ---

  Future<void> save(Facture facture) async {
    await _repository.insertOrUpdate(facture);
    debugPrint("Document ${facture.number} sauvegardé avec succès.");
  }

  Future<bool> delete(String id) async {
    try {
      await _repository.deleteWithAchats(id);
      return true;
    } catch (e) {
      debugPrint("Erreur lors de la suppression du document $id : $e");
      return false;
    }
  }

  Future<void> duplicate(String originalId, Facture newFacture) async {
    try {
      await _repository.duplicateFull(originalId, newFacture);
    } catch (e) {
      debugPrint("Erreur lors de la duplication : $e");
      rethrow;
    }
  }

  /// NOUVEAU : Convertit une Pro forma en Facture réelle
  Future<void> convertToInvoice(Facture proforma) async {
    proforma.isProforma = false;
    proforma.number = generateUniqueNumber(isProforma: false);
    proforma.status = "Brouillon"; // On réinitialise le cycle de vie
    await save(proforma);
  }

  // --- UTILITAIRES DE NUMÉROTATION ---

  /// Génère un numéro unique avec préfixe intelligent
  /// [isProforma] : true -> PRO-YYMMDDHHMMSS, false -> FAC-YYMMDDHHMMSS
  String generateUniqueNumber({bool isProforma = false}) {
    final now = DateTime.now();
    final prefix = isProforma ? "PRO-" : "FAC-";
    final timestamp = "${now.year.toString().substring(2)}${_p(now.month)}${_p(now.day)}${_p(now.hour)}${_p(now.minute)}${_p(now.second)}";
    return "$prefix$timestamp";
  }

  String _p(int n) => n.toString().padLeft(2, '0');
}