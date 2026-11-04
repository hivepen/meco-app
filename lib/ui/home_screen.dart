import 'package:flutter/material.dart';
import '../models/nauta_account.dart';
import '../state/nauta_view_model.dart';
import 'app_icons.dart';
import 'nauta_theme.dart';

class HomeScreen extends StatelessWidget {
  final UiState uiState;
  final List<NautaAccount> accounts;
  final void Function(NautaAccount account) onConnect;
  final VoidCallback onDisconnect;
  final void Function(int timeMillis) onScheduleDisconnect;
  final VoidCallback onCancelSchedule;

  const HomeScreen({
    super.key,
    required this.uiState,
    required this.accounts,
    required this.onConnect,
    required this.onDisconnect,
    required this.onScheduleDisconnect,
    required this.onCancelSchedule,
  });

  void _showScheduleDialog(BuildContext context) {
    final controller = TextEditingController(text: '30');
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Programar Desconexión'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Introduce en cuántos minutos deseas desconectar la sesión actual:',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16.0),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                maxLines: 1,
                decoration: const InputDecoration(
                  labelText: 'Minutos',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                final mins = int.tryParse(controller.text.trim()) ?? 0;
                if (mins > 0) {
                  onScheduleDisconnect(
                    DateTime.now().millisecondsSinceEpoch + mins * 60 * 1000,
                  );
                }
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Programar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    NautaAccount? activeAccount;
    for (final acc in accounts) {
      if (acc.fullUsername == uiState.activeUsername) {
        activeAccount = acc;
        break;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 48.0),
          const Padding(
            padding: EdgeInsets.only(bottom: 24.0),
            child: CuteRouterGraphic(height: 156.0),
          ),
          if (uiState.isOnline) ...[
            if (activeAccount != null) ...[
              Container(
                width: 64.0,
                height: 64.0,
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(activeAccount.avatarColor),
                ),
                alignment: Alignment.center,
                child: Icon(
                  getIconByName(activeAccount.iconName),
                  color: Colors.white,
                  size: 32.0,
                ),
              ),
              const SizedBox(height: 8.0),
            ],
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Text(
                uiState.activeUsername,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ),
            if (uiState.remainingProgress > 0) ...[
              FractionallySizedBox(
                widthFactor: 0.8,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4.0),
                  child: LinearProgressIndicator(
                    value: uiState.remainingProgress.clamp(0.0, 1.0),
                    minHeight: 8.0,
                    color: colorScheme.primary,
                    backgroundColor: colorScheme.primaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 8.0),
            ],
            FractionallySizedBox(
              widthFactor: 0.85,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Conectado',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        formatTime(uiState.sessionDurationSecs),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Restante',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        formatTime(uiState.remainingSecs),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16.0),
            Card(
              color: colorScheme.surface,
              elevation: 0.0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      AppIcons.attachMoney,
                      color: Colors.grey,
                      size: 20.0,
                    ),
                    const SizedBox(width: 4.0),
                    Text(
                      '${uiState.currentCost.toStringAsFixed(2)} CUP',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32.0),
          ] else ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 32.0),
              child: Text(
                'DESCONECTADO',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.withOpacity(0.5),
                ),
              ),
            ),
          ],
          if (uiState.isOnline) ...[
            FractionallySizedBox(
              widthFactor: 0.9,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 56.0,
                      child: ElevatedButton(
                        onPressed: onDisconnect,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.surface,
                          foregroundColor: colorScheme.error,
                          elevation: 2.0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24.0),
                          ),
                        ),
                        child: const Text(
                          'Desconectar',
                          style: TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16.0),
                  SizedBox(
                    width: 56.0,
                    height: 56.0,
                    child: IconButton.filled(
                      onPressed: () {
                        if (uiState.scheduledDisconnectTime > 0) {
                          onCancelSchedule();
                        } else {
                          _showScheduleDialog(context);
                        }
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: uiState.scheduledDisconnectTime > 0
                            ? colorScheme.primary
                            : colorScheme.surface,
                        foregroundColor: uiState.scheduledDisconnectTime > 0
                            ? colorScheme.onPrimary
                            : colorScheme.onSurface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                      ),
                      icon: Icon(
                        uiState.scheduledDisconnectTime > 0
                            ? AppIcons.timerOff
                            : AppIcons.timer,
                        semanticLabel: 'Programar desconexión',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (accounts.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Text(
                'Toca una cuenta para iniciar la sesión',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: Colors.grey.withOpacity(0.6),
                ),
              ),
            ),
            SizedBox(
              height: 88.0,
              child: Center(
                child: ListView.separated(
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  itemCount: accounts.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 20.0),
                  itemBuilder: (context, index) {
                    final account = accounts[index];
                    final isConnectingThis = uiState.isLoading &&
                        uiState.connectingAccountId == account.id;
                    return Card(
                      shape: const CircleBorder(),
                      color: Color(account.avatarColor),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: uiState.isLoading ? null : () => onConnect(account),
                        child: SizedBox(
                          width: 72.0,
                          height: 72.0,
                          child: Center(
                            child: isConnectingThis
                                ? const SizedBox(
                                    width: 36.0,
                                    height: 36.0,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 3.0,
                                    ),
                                  )
                                : Icon(
                                    getIconByName(account.iconName),
                                    color: Colors.white,
                                    size: 36.0,
                                  ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
          const Spacer(),
        ],
      ),
    );
  }
}
