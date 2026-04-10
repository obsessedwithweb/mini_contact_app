import 'package:flutter/material.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// International phone number input styled to match the Ghost Border design.
///
/// Default country is Algeria (DZ). Includes built-in libphonenumber
/// validation and country picker with flags.
class PhoneInputField extends StatelessWidget {
  const PhoneInputField({
    super.key,
    required this.controller,
    required this.onInputChanged,
    required this.onInputValidated,
    this.initialValue,
  });

  final TextEditingController controller;
  final ValueChanged<PhoneNumber> onInputChanged;
  final ValueChanged<bool> onInputValidated;
  final PhoneNumber? initialValue;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return InternationalPhoneNumberInput(
      onInputChanged: onInputChanged,
      onInputValidated: onInputValidated,
      textFieldController: controller,
      initialValue: initialValue ?? PhoneNumber(isoCode: 'DZ'),
      formatInput: true,
      selectorConfig: const SelectorConfig(
        selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
        useBottomSheetSafeArea: true,
        leadingPadding: 12,
        trailingSpace: false,
      ),
      selectorTextStyle: AppTypography.bodyLarge.copyWith(
        color: scheme.onSurface,
      ),
      textStyle: AppTypography.bodyLarge.copyWith(
        color: scheme.onSurface,
      ),
      cursorColor: AppColors.primary,
      inputDecoration: InputDecoration(
        labelText: 'Phone Number',
        hintText: 'Enter phone number',
        hintStyle: AppTypography.bodyMedium.copyWith(
          color: scheme.onSurfaceVariant.withAlpha((0.5 * 255).round()),
        ),
        labelStyle: AppTypography.labelMedium.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        floatingLabelStyle: AppTypography.labelSmall.copyWith(
          color: AppColors.primary,
        ),
        errorStyle: AppTypography.labelSmall.copyWith(
          color: scheme.error,
        ),
      ),
      autoValidateMode: AutovalidateMode.onUserInteraction,
      errorMessage: 'Invalid phone number',
    );
  }
}
