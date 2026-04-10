import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/database_helper.dart';
import '../models/user.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/image_picker_area.dart';
import '../widgets/phone_input_field.dart';
import '../widgets/section_header.dart';
import '../widgets/unsaved_changes_dialog.dart';

/// Full-page form to create a new user record.
class AddUserScreen extends StatefulWidget {
  const AddUserScreen({super.key});

  @override
  State<AddUserScreen> createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  String _imageBase64 = '';
  bool _isSaving = false;
  String _fullPhoneNumber = '';
  bool _isPhoneValid = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _titleCtrl.dispose();
    _dobCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  bool _hasUnsavedChanges() {
    return _nameCtrl.text.trim().isNotEmpty ||
        _titleCtrl.text.trim().isNotEmpty ||
        _dobCtrl.text.trim().isNotEmpty ||
        _emailCtrl.text.trim().isNotEmpty ||
        _fullPhoneNumber.isNotEmpty ||
        _imageBase64.isNotEmpty;
  }

  void _onPopInvoked(bool didPop) async {
    if (didPop) return;
    
    if (_hasUnsavedChanges()) {
      final discard = await UnsavedChangesDialog.show(context);
      if (discard && mounted) {
        Navigator.pop(context); // Actually pop
      }
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1920),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.primary,
                  onPrimary: AppColors.onPrimary,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      _dobCtrl.text = DateFormat('dd MMM yyyy').format(picked);
    }
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    final emailRegex = RegExp(
      r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$",
    );
    if (!emailRegex.hasMatch(value.trim())) return 'Invalid email format';
    // Must have at least one dot after @
    final domain = value.trim().split('@').last;
    if (!domain.contains('.')) return 'Email must include a domain (e.g. .com)';
    return null;
  }

  Future<void> _save() async {
    final formValid = _formKey.currentState!.validate();
    if (!formValid || !_isPhoneValid) {
      if (!_isPhoneValid) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a valid phone number')),
        );
      }
      return;
    }

    setState(() => _isSaving = true);

    final user = User(
      name: _nameCtrl.text.trim(),
      title: _titleCtrl.text.trim(),
      dob: _dobCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _fullPhoneNumber,
      image: _imageBase64,
    );

    await DatabaseHelper.instance.insertUser(user);

    if (mounted) {
      // Use maybePop instead of pop so we don't trigger PopScope loop
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          // Only trigger dialog logic if it's not a successful save
          if (result == true) {
            Navigator.pop(context, true);
          } else {
            _onPopInvoked(didPop);
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'New Contact',
            style: AppTypography.headlineSmall.copyWith(
              color: scheme.onSurface,
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: scheme.onSurface),
            // Call Navigator directly, PopScope will intercept unless we manually pop
            onPressed: () => Navigator.maybePop(context),
          ),
        ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Photo Picker ──
              Center(
                child: ImagePickerArea(
                  imageBase64: _imageBase64,
                  onImagePicked: (encoded) {
                    setState(() => _imageBase64 = encoded);
                  },
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Tap to add photo',
                  style: AppTypography.labelSmall.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // ── Personal Info Section ──
              const SectionHeader(title: 'PERSONAL INFO'),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Full Name',
                controller: _nameCtrl,
                prefixIcon: Icons.person_outline_rounded,
                textCapitalization: TextCapitalization.words,
                validator: _validateRequired,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Title / Role',
                controller: _titleCtrl,
                hintText: 'e.g. Software Engineer',
                prefixIcon: Icons.work_outline_rounded,
                textCapitalization: TextCapitalization.words,
                validator: _validateRequired,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Date of Birth',
                controller: _dobCtrl,
                prefixIcon: Icons.calendar_today_rounded,
                readOnly: true,
                onTap: _pickDate,
                validator: _validateRequired,
              ),

              const SizedBox(height: 28),

              // ── Contact Info Section ──
              const SectionHeader(title: 'CONTACT INFO'),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Email',
                controller: _emailCtrl,
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: _validateEmail,
              ),
              const SizedBox(height: 16),
              PhoneInputField(
                controller: _phoneCtrl,
                onInputChanged: (phone) {
                  _fullPhoneNumber = phone.phoneNumber ?? '';
                },
                onInputValidated: (isValid) {
                  _isPhoneValid = isValid;
                },
              ),

              const SizedBox(height: 40),

              // ── Save Button ──
              AppButton(
                label: 'Save Contact',
                onPressed: _isSaving ? null : _save,
                isLoading: _isSaving,
                isExpanded: true,
                icon: Icons.check_rounded,
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
