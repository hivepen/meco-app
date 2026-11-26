import 'package:flutter/foundation.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import '../models/nauta_account.dart';
import '../state/nauta_view_model.dart';
import 'app_icons.dart';
import 'nauta_theme.dart';

class AccountsScreen extends StatelessWidget {
  final UiState uiState;
  final List<NautaAccount> accounts;
  final void Function(NautaAccount account) onConnect;
  final VoidCallback onDisconnect;
  final void Function(NautaAccount account) onDeleteAccount;
  final void Function(NautaAccount account) onEditAccount;
  final VoidCallback onClearError;
  final VoidCallback onAddAccount;

  const AccountsScreen({
    super.key,
    required this.uiState,
    required this.accounts,
    required this.onConnect,
    required this.onDisconnect,
    required this.onDeleteAccount,
    required this.onEditAccount,
    required this.onClearError,
    required this.onAddAccount,
  });

  void _showAccountBottomSheet(BuildContext context, NautaAccount account) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.rectangle,
                  borderRadius: BorderRadius.only(
                      topLeft:Radius.circular(26),
                      topRight: Radius.circular(26),
                      bottomLeft: Radius.circular(4),
                      bottomRight: Radius.circular(4)),
                  color: Color(account.avatarColor),
                ),
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30.0),
                  child: Icon(
                    getIconByName(account.iconName),
                    color: Colors.white,
                    size: 40.0,
                  ),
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
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28.0),
                    ),
                    horizontalTitleGap: 28,
                    contentPadding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      onEditAccount(account);
                    },
                    leading: Container(
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.colorScheme.primaryContainer),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Icon(
                          AppIcons.edit,
                          color: colorScheme.onPrimaryContainer,
                          semanticLabel: 'Editar',
                        ),
                      ),
                    ),
                    title: const Text('Editar'),
                  ),
                  ListTile(
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      onDeleteAccount(account);
                    },
                    horizontalTitleGap: 28,
                    contentPadding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28.0),
                    ),
                    leading: Container(
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.colorScheme.errorContainer),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Icon(
                          AppIcons.delete,
                          color: colorScheme.error,
                          semanticLabel: 'Eliminar',
                        ),
                      ),
                    ),
                    title: const Text('Eliminar'),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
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
              if (defaultTargetPlatform == TargetPlatform.macOS)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0, right: 8.0),
                  child: GlassIconButton(
                    icon: Icon(AppIcons.add),
                    onPressed: onAddAccount,
                    semanticLabel: 'Añadir cuenta',
                  ),
                ),
            ],
          ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.only(
                bottom: defaultTargetPlatform == TargetPlatform.macOS ? 16.0 : 80.0,
              ),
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

    return Card.filled(
      color: colorScheme.surface,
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
                    backgroundColor: colorScheme.error.withValues(alpha: 0.2),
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
                  child: const Text('Conectar'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
