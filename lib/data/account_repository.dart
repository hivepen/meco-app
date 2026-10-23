import '../models/nauta_account.dart';
import 'app_database.dart';

class AccountRepository {
  final AppDatabase _database;

  AccountRepository(this._database);

  Future<List<NautaAccount>> getAllAccounts() => _database.getAllAccounts();

  Future<void> insert(NautaAccount account) => _database.insertAccount(account);

  Future<void> deleteById(int id) => _database.deleteAccountById(id);

  Future<void> markAsUsed(int id) =>
      _database.updateLastUsed(id, DateTime.now().millisecondsSinceEpoch);
}
