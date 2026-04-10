import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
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

/// Edit screen — pre-filled form for updating an existing user record.
class EditUserScreen extends StatefulWidget {
  const EditUserScreen({super.key, required this.user});

  final User user;

  @override
  State<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends State<EditUserScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _dobCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;

  late String _imageBase64;
  bool _isSaving = false;
  late String _fullPhoneNumber;
  bool _isPhoneValid = true; // assume valid on load since data was validated at creation

  PhoneNumber? _initialPhone;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.user.name);
    _titleCtrl = TextEditingController(text: widget.user.title);
    _dobCtrl = TextEditingController(text: widget.user.dob);
    _emailCtrl = TextEditingController(text: widget.user.email);
    _phoneCtrl = TextEditingController();
    _imageBase64 = widget.user.image;
    _fullPhoneNumber = widget.user.phone;

    // Parse existing phone number to set initial country + number
    _parseInitialPhone();
  }

  bool _hasUnsavedChanges() {
    return _nameCtrl.text.trim() != widget.user.name ||
        _titleCtrl.text.trim() != widget.user.title ||
        _dobCtrl.text.trim() != widget.user.dob ||
        _emailCtrl.text.trim() != widget.user.email ||
        _fullPhoneNumber != widget.user.phone ||
        _imageBase64 != widget.user.image;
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

  Future<void> _parseInitialPhone() async {
    try {
      final parsed = await PhoneNumber.getRegionInfoFromPhoneNumber(
        widget.user.phone,
      );
      if (mounted) {
        setState(() => _initialPhone = parsed);
      }
    } catch (_) {
      // Fallback: just put the raw number in the controller field
      if (mounted) {
        setState(() {
          _initialPhone = PhoneNumber(
            phoneNumber: widget.user.phone,
            isoCode: 'DZ',
          );
        });
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _titleCtrl.dispose();
    _dobCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    // Try to parse existing DOB as initial date
    DateTime initialDate;
    try {
      initialDate = DateFormat('dd MMM yyyy').parse(_dobCtrl.text);
    } catch (_) {
      initialDate = DateTime(2000);
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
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

    final updated = widget.user.copyWith(
      name: _nameCtrl.text.trim(),
      title: _titleCtrl.text.trim(),
      dob: _dobCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _fullPhoneNumber,
      image: _imageBase64,
    );

    await DatabaseHelper.instance.updateUser(updated);

    if (mounted) {
      Navigator.pop(context, updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          if (result != null) {
            // successful save returned `updated` user
            Navigator.pop(context, result);
          } else {
            _onPopInvoked(didPop);
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Edit Contact',
            style: AppTypography.headlineSmall.copyWith(
              color: scheme.onSurface,
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: scheme.onSurface),
            // Call Navigator directly so PopScope intercepts
            onPressed: () => Navigator.maybePop(context),
          ),
        ),
      body: _initialPhone == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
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
                        'Tap to change photo',
                        style: AppTypography.labelSmall.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // ── Personal Info ──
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

                    // ── Contact Info ──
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
                      initialValue: _initialPhone,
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
                      label: 'Update Contact',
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
