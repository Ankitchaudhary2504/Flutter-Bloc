import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app_colors/app_colors.dart';
import 'app_text_field.dart';

class AppPhoneField extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final String label;
  final String countryCode;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final void Function(String)? onChanged;
  final bool readOnly;

  const AppPhoneField({
    super.key,
    required this.controller,
    this.validator,
    this.label = 'Mobile Number',
    this.countryCode = '+91',
    this.textInputAction,
    this.focusNode,
    this.onChanged,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CountryCodeBox(code: countryCode),
            const SizedBox(width: 10),
            Expanded(
              child: AppTextField(
                controller: controller,
                hint: 'Enter mobile number',
                keyboardType: TextInputType.phone,
                maxLength: 10,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: validator,
                textInputAction: textInputAction ?? TextInputAction.done,
                focusNode: focusNode,
                onChanged: onChanged,
                readOnly: readOnly,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CountryCodeBox extends StatelessWidget {
  final String code;
  const _CountryCodeBox({required this.code});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.greyShade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.greyShade300),
      ),
      alignment: Alignment.center,
      child: Text(
        code,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.black,
        ),
      ),
    );
  }
}
