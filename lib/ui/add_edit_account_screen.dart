import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../models/nauta_account.dart';
import 'app_icons.dart';
import 'nauta_theme.dart';

class AddEditAccountScreen extends StatefulWidget {
  final NautaAccount? accountToEdit;
  final void Function(
    int? id,
    String username,
    String domain,
    String password,
    String iconName,
    int avatarColor,
  ) onSave;
  final VoidCallback onCancel;
  final bool canCancel;

  const AddEditAccountScreen({
    super.key,
    required this.accountToEdit,
    required this.onSave,
    required this.onCancel,
    required this.canCancel,
  });

  @override
  State<AddEditAccountScreen> createState() => _AddEditAccountScreenState();
}

class _AddEditAccountScreenState extends State<AddEditAccountScreen> {
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;
  late String _domain;
  late String _selectedIcon;
  late int _selectedColor;

  static const List<String> _domains = ['@nauta.com.cu', '@nauta.co.cu'];

  @override
  void initState() {
    super.initState();
    final acc = widget.accountToEdit;
    _usernameController = TextEditingController(text: acc?.username ?? '');
    _passwordController =
        TextEditingController(text: acc?.passwordEncrypted ?? '');
    _domain = acc?.domain ?? '@nauta.com.cu';
    _selectedIcon = acc?.iconName ?? 'Public';
    _selectedColor = acc?.avatarColor ??
        availableColors[Random().nextInt(availableColors.length)];
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16.0, bottom: 24.0),
          child: Text(
            widget.accountToEdit == null ? 'Nueva Cuenta' : 'Editar Cuenta',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
        ),
        // Avatar Preview
        Center(
          child: Container(
            width: 80.0,
            height: 80.0,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color(_selectedColor),
            ),
            alignment: Alignment.center,
            child: Icon(
              getIconByName(_selectedIcon),
              color: Colors.white,
              size: 40.0,
            ),
          ),
        ),
        const SizedBox(height: 16.0),

        // Color Selection
        Center(
          child: Text(
            'Color del perfil:',
            style: theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(height: 8.0),
        SizedBox(
          height: 40.0,
          child: Center(
            child: ListView.separated(
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              itemCount: availableColors.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12.0),
              itemBuilder: (context, index) {
                final colorValue = availableColors[index];
                final isSelected = _selectedColor == colorValue;
                return MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedColor = colorValue;
                      });
                    },
                    child: Container(
                      width: 40.0,
                      height: 40.0,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(colorValue),
                        border: isSelected
                            ? Border.all(color: colorScheme.onSurface, width: 3.0)
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: isSelected
                          ? Icon(AppIcons.check, color: Colors.white, size: 20.0)
                          : null,
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // Icon Selection
        Padding(
          padding: const EdgeInsets.only(top: 24.0, bottom: 8.0),
          child: Center(
            child: Text(
              'Elige un ícono:',
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ),
        SizedBox(
          height: 48.0,
          child: Center(
            child: ListView.separated(
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              itemCount: iconOptions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12.0),
              itemBuilder: (context, index) {
                final iconName = iconOptions[index];
                final isSelected = _selectedIcon == iconName;
                return MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedIcon = iconName;
                      });
                    },
                    child: Container(
                      width: 48.0,
                      height: 48.0,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected
                            ? colorScheme.primaryContainer
                            : Colors.transparent,
                        border: Border.all(
                          color: isSelected
                              ? colorScheme.primary
                              : Colors.grey.shade400,
                          width: isSelected ? 2.0 : 1.0,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        getIconByName(iconName),
                        color: isSelected ? colorScheme.primary : Colors.grey,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        const SizedBox(height: 24.0),

        // Username & Domain Row
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: TextField(
                controller: _usernameController,
                decoration: InputDecoration(
                  labelText: 'Usuario',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                ),
                maxLines: 1,
              ),
            ),
            const SizedBox(width: 8.0),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _domain,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                ),
                items: _domains
                    .map(
                      (option) => DropdownMenuItem<String>(
                        value: option,
                        child: Text(option),
                      ),
                    )
                    .toList(),
                onChanged: (selectionOption) {
                  if (selectionOption == null) return;
                  setState(() {
                    _domain = selectionOption;
                    if (_selectedIcon == 'Public' &&
                        _domain == '@nauta.co.cu') {
                      _selectedIcon = 'Home';
                    } else if (_selectedIcon == 'Home' &&
                        _domain == '@nauta.com.cu') {
                      _selectedIcon = 'Public';
                    }
                  });
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 16.0),

        // Password
        TextField(
          controller: _passwordController,
          obscureText: true,
          keyboardType: TextInputType.visiblePassword,
          maxLines: 1,
          decoration: InputDecoration(
            labelText: 'Contraseña',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.0),
            ),
          ),
        ),

        const SizedBox(height: 32.0),

        // Save Button
        SizedBox(
          width: double.infinity,
          height: 56.0,
          child: FilledButton(
            style: FilledButton.styleFrom(
              shape: RoundedCornerShape(16.0),
            ),
            onPressed: () {
              final username = _usernameController.text;
              final password = _passwordController.text;
              if (username.trim().isNotEmpty && password.trim().isNotEmpty) {
                widget.onSave(
                  widget.accountToEdit?.id,
                  username,
                  _domain,
                  password,
                  _selectedIcon,
                  _selectedColor,
                );
              }
            },
            child: const Text(
              'Guardar Cuenta',
              style: TextStyle(fontSize: 18.0),
            ),
          ),
        ),

        if (widget.canCancel)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Center(
              child: TextButton(
                onPressed: widget.onCancel,
                child: const Text('Cancelar'),
              ),
            ),
          ),

        const SizedBox(height: 32.0),
      ],
    );
  }
}

class RoundedCornerShape extends RoundedRectangleBorder {
  RoundedCornerShape(double radius)
      : super(borderRadius: BorderRadius.circular(radius));
}
