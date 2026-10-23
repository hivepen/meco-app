import 'package:flutter/material.dart';
import '../state/nauta_view_model.dart';

class SettingsScreen extends StatelessWidget {
  final UiState uiState;
  final void Function(bool enabled) onDeveloperModeChanged;
  final void Function(int mode) onThemeModeChanged;
  final void Function(double international, double national) onRatesChanged;

  const SettingsScreen({
    super.key,
    required this.uiState,
    required this.onDeveloperModeChanged,
    required this.onThemeModeChanged,
    required this.onRatesChanged,
  });

  void _showRatesDialog(BuildContext context) {
    final intController =
        TextEditingController(text: uiState.rateInternational.toString());
    final natController =
        TextEditingController(text: uiState.rateNational.toString());

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Configurar Tarifas'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: intController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Internacional (CUP/h)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8.0),
              TextField(
                controller: natController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Nacional (CUP/h)',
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
                final intl = double.tryParse(intController.text.trim()) ??
                    uiState.rateInternational;
                final natl = double.tryParse(natController.text.trim()) ??
                    uiState.rateNational;
                onRatesChanged(intl, natl);
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Guardar'),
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
    const themeOptions = ['Sistema', 'Claro', 'Oscuro'];

    return ListView(
      padding: const EdgeInsets.all(24.0),
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16.0, bottom: 32.0),
          child: Text(
            'Ajustes',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
        ),

        // Theme Settings
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Text(
            'Apariencia',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.primary,
            ),
          ),
        ),
        Card(
          color: colorScheme.surface,
          elevation: 2.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: List.generate(themeOptions.length, (index) {
                final title = themeOptions[index];
                return InkWell(
                  onTap: () => onThemeModeChanged(index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      children: [
                        Radio<int>(
                          value: index,
                          groupValue: uiState.themeMode,
                          onChanged: (val) {
                            if (val != null) onThemeModeChanged(val);
                          },
                        ),
                        const SizedBox(width: 8.0),
                        Text(
                          title,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),

        const SizedBox(height: 24.0),

        // Tariff Settings
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Text(
            'Tarifas (CUP / Hora)',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.primary,
            ),
          ),
        ),
        Card(
          color: colorScheme.surface,
          elevation: 2.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.0),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _showRatesDialog(context),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Internacional: ${uiState.rateInternational} CUP',
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        'Nacional: ${uiState.rateNational} CUP',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const Icon(
                    Icons.edit,
                    color: Colors.grey,
                    semanticLabel: 'Editar Tarifas',
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 24.0),

        // Developer Mode
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Text(
            'Avanzado',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.primary,
            ),
          ),
        ),
        Card(
          color: colorScheme.surface,
          elevation: 2.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.0),
          ),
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
                        'Modo Desarrollador',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          'Muestra información sensible al conectar.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 16.0),
                  child: Switch(
                    value: uiState.isDeveloperModeEnabled,
                    onChanged: onDeveloperModeChanged,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
