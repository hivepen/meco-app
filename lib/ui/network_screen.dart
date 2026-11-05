import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/connection_status.dart';
import '../state/nauta_view_model.dart';
import 'app_icons.dart';

class NetworkScreen extends StatelessWidget {
  final UiState uiState;
  final VoidCallback onRefresh;
  final VoidCallback onTestSpeed;

  const NetworkScreen({
    super.key,
    required this.uiState,
    required this.onRefresh,
    required this.onTestSpeed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    String statusText;
    switch (uiState.connectionStatus) {
      case ConnectionStatus.international:
        statusText = 'Internacional';
        break;
      case ConnectionStatus.national:
        statusText = 'Nacional';
        break;
      case ConnectionStatus.disconnected:
        statusText = 'Portal Cautivo (Sin Autenticar)';
        break;
      case ConnectionStatus.noAdsl:
        statusText = 'Sin ADSL o Portal Inaccesible';
        break;
      case ConnectionStatus.noNetwork:
        statusText = 'Desconectado';
        break;
    }

    Color statusColor;
    switch (uiState.connectionStatus) {
      case ConnectionStatus.international:
      case ConnectionStatus.national:
        statusColor = const Color(0xFF4CAF50);
        break;
      case ConnectionStatus.disconnected:
        statusColor = const Color(0xFFFF9800);
        break;
      case ConnectionStatus.noAdsl:
      case ConnectionStatus.noNetwork:
        statusColor = colorScheme.error;
        break;
    }

    String speedText;
    if (uiState.speedMbps != null) {
      speedText = uiState.speedMbps! < 0 ? 'Error' : '${uiState.speedMbps} Mbps';
    } else {
      speedText = 'No medido';
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Padding(
            //   padding: const EdgeInsets.only(top: 6.0, bottom: 32.0),
            //   child: Text(
            //     'Red y Diagnóstico',
            //     style: theme.textTheme.headlineMedium?.copyWith(
            //       fontWeight: FontWeight.bold,
            //       color: colorScheme.onSurface,
            //     ),
            //   ),
            // ),
            Card.filled(
              color: colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Calidad de Señal',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        NetworkStatItem(
                          icon: AppIcons.wifi,
                          label: 'Wi-Fi',
                          value: uiState.wifiSignal != null
                              ? '${uiState.wifiSignal}%'
                              : 'No disponible',
                        ),
                        NetworkStatItem(
                          icon: AppIcons.cellTower,
                          label: 'Celular',
                          value: uiState.cellSignal != null
                              ? '${uiState.cellSignal}%'
                              : 'No disponible',
                        ),
                      ],
                    ),
                    const SizedBox(height: 64.0),
                    // Text(
                    //   'Estado de Conexión',
                    //   style: theme.textTheme.titleMedium?.copyWith(
                    //     fontWeight: FontWeight.bold,
                    //   ),
                    // ),
                    // const SizedBox(height: 16.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 12.0,
                          height: 12.0,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: statusColor,
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        Flexible(
                          child: Text(
                            statusText,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24.0),
                    if (uiState.isTestingSpeed) ...[
                      const CircularProgressIndicator(),
                      const Padding(
                        padding: EdgeInsets.only(top: 16.0),
                        child: Text(
                          'Midiendo velocidad...',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ] else ...[
                      if (uiState.speedMbps != null && uiState.speedMbps! > 0)
                        const Text(
                          'Velocidad',
                          style: TextStyle(color: Colors.grey),
                        ),
                      if(uiState.speedMbps != null) Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          speedText,
                          style: theme.textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: speedText =='Error' ? colorScheme.error : colorScheme.primary,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: FilledButton(
                          onPressed: onTestSpeed,
                          style: FilledButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                          ),
                          child: Text(
                            uiState.speedMbps == null
                                ? 'Medir velocidad'
                                : 'Volver a medir',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16.0),
            if (uiState.gatewayIp != null) ...[
              Card(
                color: colorScheme.surface,
                elevation: 2.0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.0),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    launchUrl(
                      Uri.parse('http://${uiState.gatewayIp}'),
                      mode: LaunchMode.inAppBrowserView,
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Configuración del Router',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'IP: ${uiState.gatewayIp}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          AppIcons.router,
                          color: colorScheme.primary,
                          semanticLabel: 'Router',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16.0),
            ],
            TextButton.icon(
              onPressed: onRefresh,
              icon: Icon(AppIcons.refresh),
              label: const Text('Refrescar Estado'),
            ),
          ],
        ),
      ),
    );
  }
}

class NetworkStatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const NetworkStatItem({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(
          icon,
          semanticLabel: label,
          color: theme.colorScheme.primary,
          size: 32.0,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}
