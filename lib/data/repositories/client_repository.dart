import '../models/client_model.dart';

abstract class ClientRepository {
  Future<List<ClientModel>> getClients();
  Future<ClientModel?> getClientById(String id);
  Future<void> addClient(ClientModel client);
  Future<void> updateClient(ClientModel client);
  Future<void> deleteClient(String id);
  
}
