import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/core_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_ui.dart';
import '../auth/data/cities_repository.dart';
import '../auth/providers/auth_provider.dart';
import 'data/user_profile_repository.dart';
import 'providers/profile_provider.dart';

final userProfileRepositoryProvider = Provider<UserProfileRepository>((ref) {
  return UserProfileRepository(ref.watch(apiClientProvider));
});

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _selectedCityId;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadProfile);
  }

  /// Profile data comes from the server (GET /api/users/me), not local storage.
  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final profile = await ref.read(userProfileRepositoryProvider).getMe();
      if (!mounted) return;

      _firstNameController.text = profile.firstName;
      _lastNameController.text = profile.lastName;
      _phoneController.text = profile.phoneNumber ?? '';
      setState(() {
        _selectedCityId = profile.cityId;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = error.toString();
      });
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Persist on the server first - it is the source of truth.
      final updated = await ref.read(userProfileRepositoryProvider).updateMe(
            firstName: _firstNameController.text,
            lastName: _lastNameController.text,
            phoneNumber: _phoneController.text,
            cityId: _selectedCityId,
          );

      // Keep local caches consistent with the saved server state.
      await ref.read(profilePreferencesProvider).saveProfileDetails(
            phoneNumber: updated.phoneNumber ?? '',
            cityId: updated.cityId ?? '',
            cityName: updated.cityName ?? '',
            preferredContact: ref.read(profileProvider).preferredContact,
          );
      await ref.read(authProvider.notifier).updateLocalProfileName(updated.fullName);

      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully.')),
      );
      context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const AppLoadingState();
    }

    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: AppMessageCard(
            icon: Icons.error_outline,
            message: _loadError!,
            actionLabel: 'Retry',
            onAction: _loadProfile,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.page),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _firstNameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'First name',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'First name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _lastNameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Last name',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Last name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Phone number',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Phone number is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            _buildCityDropdown(),
            const SizedBox(height: 24),
            AppPrimaryButton(
              label: 'Save Changes',
              isLoading: _isSaving,
              onPressed: _isSaving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCityDropdown() {
    final citiesAsync = ref.watch(citiesProvider);

    return citiesAsync.when(
      loading: () => const InputDecorator(
        decoration: InputDecoration(labelText: 'City'),
        child: SizedBox(
          height: 20,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Loading cities...', style: TextStyle(color: AppTheme.textMuted)),
          ),
        ),
      ),
      error: (error, _) => AppMessageCard(
        icon: Icons.error_outline,
        message: 'Failed to load cities.',
        actionLabel: 'Retry',
        onAction: () => ref.invalidate(citiesProvider),
      ),
      data: (cities) => DropdownButtonFormField<String>(
        key: ValueKey(_selectedCityId),
        initialValue:
            cities.any((city) => city.id == _selectedCityId) ? _selectedCityId : null,
        decoration: const InputDecoration(
          labelText: 'City',
        ),
        items: cities
            .map(
              (city) => DropdownMenuItem(
                value: city.id,
                child: Text(city.name),
              ),
            )
            .toList(),
        onChanged: (value) => setState(() => _selectedCityId = value),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'City is required';
          }
          return null;
        },
      ),
    );
  }
}
