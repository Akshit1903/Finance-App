import 'package:finance_al/src/clients/google_workspace_client.dart';
import 'package:finance_al/src/clients/home_server_client.dart';
import 'package:finance_al/src/config/auth_config.dart';
import 'package:finance_al/src/features/external_transactions/external_transaction_repository.dart';
import 'package:finance_al/src/services/accounts_repository.dart';
import 'package:finance_al/src/services/auth_service.dart';
import 'package:finance_al/src/services/prefs_service.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt getIt = GetIt.instance;

void setUpLocators() {
  // Clients
  getIt.registerLazySingleton<GoogleWorkspaceClient>(
    () => GoogleWorkspaceClient(),
  );

  // Services
  getIt.registerLazySingleton<AuthService>(
    () => AuthService(AuthConfig.getSignInClient()),
  );
  getIt.registerSingleton<HomeServerClient>(
    HomeServerClient(),
  );
  getIt.registerSingletonAsync<PrefsService>(() async {
    final sharedPrefs = await SharedPreferences.getInstance();
    return PrefsService(sharedPrefs);
  });
  getIt.registerSingletonWithDependencies<AccountsRepository>(
    () => AccountsRepository(getIt<PrefsService>(), getIt<HomeServerClient>()),
    dependsOn: [PrefsService],
  );
  getIt.registerSingletonWithDependencies<ExternalTransactionRepository>(
    () => ExternalTransactionRepository(
        getIt<PrefsService>(), getIt<HomeServerClient>()),
    dependsOn: [PrefsService],
  );
}
