import 'package:flutter/material.dart';
import '../models/nauta_account.dart';
import '../state/nauta_view_model.dart';
import 'nauta_theme.dart';

class AccountsScreen extends StatelessWidget {
  final UiState uiState;
  final List<NautaAccount> accounts;
  final void Function(NautaAccount account) onConnect;
  final VoidCallback onDisconnect;
  final void Function(NautaAccount account) onDeleteAccount;
  final void Function(NautaAccount account) onEditAccount;
  final VoidCallback onClearError;

  const AccountsScreen({
    super.key,
    required this.uiState,
    required this.accounts,
    required this.onConnect,
    required this.onDisconnect,
    required this.onDeleteAccount,
    required this.onEditAccount,
    required this.onClearError,
  });

  void _showAccountBottomSheet(BuildContext context, NautaAccount account) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 80.0,
                height: 80.0,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(account.avatarColor),
                ),
                alignment: Alignment.center,
                child: Icon(
                  getIconByName(account.iconName),
                  color: Colors.white,
                  size: 40.0,
                ),
              ),
              const SizedBox(height: 16.0),
              Text(
                account.username,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                account.domain,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 32.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      SizedBox(
                        width: 56.0,
                        height: 56.0,
                        child: IconButton.filled(
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            onEditAccount(account);
                          },
                          style: IconButton.styleFrom(
                            backgroundColor: colorScheme.primaryContainer,
                          ),
                          icon: Icon(
                            Icons.edit,
                            color: colorScheme.onPrimaryContainer,
                            semanticLabel: 'Editar',
                          ),
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      Text(
                        'Editar',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      SizedBox(
                        width: 56.0,
                        height: 56.0,
                        child: IconButton.filled(
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            onDeleteAccount(account);
                          },
                          style: IconButton.styleFrom(
                            backgroundColor: colorScheme.errorContainer,
                          ),
                          icon: Icon(
                            Icons.delete,
                            color: colorScheme.error,
                            semanticLabel: 'Eliminar',
                          ),
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      Text(
                        'Eliminar',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 48.0),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16.0),
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0, left: 8.0),
            child: Text(
              'Mis Cuentas',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 80.0),
              itemCount: accounts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12.0),
              itemBuilder: (context, index) {
                final account = accounts[index];
                return AccountCard(
                  account: account,
                  isOnline: uiState.isOnline,
                  isLoading: uiState.isLoading,
                  isConnecting: uiState.connectingAccountId == account.id,
                  activeUsername: uiState.activeUsername,
                  onConnect: () => onConnect(account),
                  onDisconnect: onDisconnect,
                  onClickCard: () => _showAccountBottomSheet(context, account),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class AccountCard extends StatelessWidget {
  final NautaAccount account;
  final bool isOnline;
  final bool isLoading;
  final bool isConnecting;
  final String activeUsername;
  final VoidCallback onConnect;
  final VoidCallback onDisconnect;
  final VoidCallback onClickCard;

  const AccountCard({
    super.key,
    required this.account,
    required this.isOnline,
    this.isLoading = false,
    this.isConnecting = false,
    required this.activeUsername,
    required this.onConnect,
    required this.onDisconnect,
    required this.onClickCard,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isActive = isOnline && account.fullUsername == activeUsername;
    final canConnect = !isOnline && !isLoading;

    return Card(
      color: colorScheme.surface,
      elevation: 2.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isLoading ? null : onClickCard,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 52.0,
                height: 52.0,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(account.avatarColor),
                ),
                alignment: Alignment.center,
                child: isConnecting
                    ? const SizedBox(
                        width: 28.0,
                        height: 28.0,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.0,
                        ),
                      )
                    : Icon(
                        getIconByName(account.iconName),
                        color: Colors.white,
                        size: 28.0,
                      ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      account.username,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      account.domain,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              if (isActive)
                FilledButton(
                  onPressed: onDisconnect,
                  style: FilledButton.styleFrom(
                    backgroundColor: colorScheme.error.withOpacity(0.2),
                    foregroundColor: colorScheme.error,
                    elevation: 0.0,
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                  ),
                  child: const Text('Desconectar'),
                )
              else
                FilledButton(
                  onPressed: canConnect ? onConnect : null,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                  ),
                  child: const Text('Conectar'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
