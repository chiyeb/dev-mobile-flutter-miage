import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dev_mobile_flutter_miage/auth_repository.dart';
import 'package:dev_mobile_flutter_miage/theme/app_theme.dart';
import 'package:dev_mobile_flutter_miage/user_repository.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.user,
    required this.userRepository,
    required this.onLogout,
    this.onUserUpdated,
    this.onAddActivityPressed,
  });

  final AppUser user;
  final UserRepository userRepository;
  final VoidCallback onLogout;
  final ValueChanged<AppUser>? onUserUpdated;
  final VoidCallback? onAddActivityPressed;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController _loginController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _birthdayController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _postalCodeController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();

  late AppUser _loadedUser;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadedUser = widget.user;
    _loadProfile();
  }

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    _birthdayController.dispose();
    _addressController.dispose();
    _postalCodeController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _populateControllers(AppUser user) {
    _loginController.text = user.login;
    _passwordController.text = user.password;
    _birthdayController.text = formatBirthday(user.birthday);
    _addressController.text = user.address;
    _postalCodeController.text = user.postalCode;
    _cityController.text = user.city;
  }

  Future<void> _loadProfile() async {
    AppUser resolvedUser = widget.user;
    try {
      final fetched = await widget.userRepository.fetchUser(widget.user.id);
      if (fetched != null) {
        resolvedUser = fetched;
      }
    } catch (error) {
      debugPrint('Error loading user profile: $error');
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _loadedUser = resolvedUser;
      _populateControllers(resolvedUser);
      _isLoading = false;
    });
  }

  Future<void> _pickBirthday() async {
    final now = DateTime.now();
    final firstDate = DateTime(1900);
    final current =
        parseBirthday(_birthdayController.text) ??
        _loadedUser.birthday ??
        DateTime(2000, 1, 1);

    var initialDate = current;
    if (initialDate.isBefore(firstDate)) {
      initialDate = firstDate;
    } else if (initialDate.isAfter(now)) {
      initialDate = now;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: now,
    );
    if (picked != null && mounted) {
      _birthdayController.text = formatBirthday(picked);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onSavePressed() async {
    if (_isSaving) {
      return;
    }

    final birthdayInput = _birthdayController.text.trim();
    DateTime? parsedBirthday;
    if (birthdayInput.isNotEmpty) {
      parsedBirthday = parseBirthday(birthdayInput);
      if (parsedBirthday == null) {
        _showSnackBar('Format de date invalide (JJ/MM/AAAA).');
        return;
      }
    }

    final updatedUser = _loadedUser.copyWith(
      password: _passwordController.text,
      address: _addressController.text.trim(),
      postalCode: _postalCodeController.text.trim(),
      city: _cityController.text.trim(),
      birthday: parsedBirthday,
      clearBirthday: birthdayInput.isEmpty,
    );

    setState(() {
      _isSaving = true;
    });

    try {
      await widget.userRepository.updateUser(updatedUser);
      if (!mounted) {
        return;
      }
      _loadedUser = updatedUser;
      widget.onUserUpdated?.call(updatedUser);
      _showSnackBar('Profil mis à jour');
    } catch (error) {
      debugPrint('Error updating user profile: $error');
      if (!mounted) {
        return;
      }
      _showSnackBar('Impossible de mettre à jour le profil.');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final login = _loadedUser.login;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colorScheme.primary, AppColors.blue],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: Colors.white,
                      child: Text(
                        login.isEmpty
                            ? '?'
                            : login.characters.first.toUpperCase(),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            login,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Mon compte',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Informations personnelles',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                key: const Key('profile_login_field'),
                controller: _loginController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Login',
                  filled: true,
                  fillColor: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.4,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('profile_password_field'),
                controller: _passwordController,
                obscureText: true,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Mot de passe'),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('profile_birthday_field'),
                controller: _birthdayController,
                keyboardType: TextInputType.datetime,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: "Date d'anniversaire",
                  hintText: 'JJ/MM/AAAA',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    tooltip: 'Choisir une date',
                    onPressed: _pickBirthday,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('profile_address_field'),
                controller: _addressController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Adresse'),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('profile_postal_code_field'),
                controller: _postalCodeController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Code postal'),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('profile_city_field'),
                controller: _cityController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(labelText: 'Ville'),
              ),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                key: const Key('profile_save_button'),
                onPressed: _isSaving ? null : _onSavePressed,
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : const Text('Valider'),
              ),
              if (widget.onAddActivityPressed != null) ...[
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  key: const Key('profile_add_activity_button'),
                  onPressed: widget.onAddActivityPressed,
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Ajouter une activité'),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              const Divider(),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                key: const Key('profile_logout_button'),
                onPressed: widget.onLogout,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colorScheme.error,
                  side: BorderSide(color: colorScheme.error),
                ),
                icon: const Icon(Icons.logout),
                label: const Text('Se déconnecter'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
