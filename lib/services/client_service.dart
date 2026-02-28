import 'package:flutter/foundation.dart';
import '../models/client.dart';
import '../repositories/client_repository.dart';

class ClientService {
  final ClientRepository _repository = ClientRepository();

  // --- RÉCUPÉRATION ---
  Future<List<Client>> fetchAll() async {
    return await _repository.getAll();
  }

  // --- SAUVEGARDE AVEC SÉCURITÉ ---
  Future<void> save(Client client) async {
    // 1. Vérification de doublon
    final existing = await _repository.getByName(client.name, client.id);

    if (existing != null) {
      throw Exception("Le nom '${client.name}' est déjà utilisé par un autre client.");
    }

    // 2. Enregistrement
    await _repository.insertOrUpdate(client);
    debugPrint("Client enregistré : ${client.name}");
  }

  // --- SUPPRESSION AVEC VÉRIFICATION ---
  Future<bool> delete(String clientId) async {
    // 1. Vérifier les liaisons factures
    bool hasFactures = await _repository.isClientLinkedToFactures(clientId);

    if (hasFactures) {
      debugPrint("Échec suppression : le client est lié à des factures.");
      return false; 
    }

    // 2. Suppression
    int count = await _repository.deleteById(clientId);
    return count > 0;
  }

  // --- RECHERCHE ---
  Future<List<Client>> search(String query) async {
    if (query.isEmpty) return await fetchAll();
    return await _repository.searchByName(query);
  }
}