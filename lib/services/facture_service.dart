import 'package:flutter/foundation.dart';
import '../models/facture.dart';
import '../repositories/facture_repository.dart';

class FactureService {
  final FactureRepository _repository = FactureRepository();

  // --- RÉCUPÉRATION ---
  Future<List<Facture>> fetchAll() async {
    return await _repository.getAll();
  }

  // Logique de filtrage (Métier)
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
    debugPrint("Facture ${facture.number} enregistrée.");
  }

  Future<bool> delete(String id) async {
    try {
      await _repository.deleteWithAchats(id);
      debugPrint("Facture $id supprimée avec succès.");
      return true;
    } catch (e) {
      debugPrint("Erreur lors de la suppression de la facture : $e");
      return false;
    }
  }

  // --- LOGIQUE DE GÉNÉRATION (Pure) ---
  String generateInvoiceNumber() {
    final now = DateTime.now();
    final timestamp = "${now.year.toString().substring(2)}${_pad(now.month)}${_pad(now.day)}${_pad(now.hour)}${_pad(now.minute)}";
    return "FAC-$timestamp";
  }

  String _pad(int value) => value.toString().padLeft(2, '0');
}