// dart, flutter, lib/widgets/auth_widgets.dart, shared pieces for login_screen.dart + signup_screen.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

Widget authField({
  required TextEditingController controller,
  required String hint,
  IconData? icon,
  Widget? prefixWidget,
  Widget? suffix,
  bool obscure = false,
  TextInputType keyboardType = TextInputType.text,
  TextInputAction textInputAction = TextInputAction.next,
  List<String>? autofillHints,
  ValueChanged<String>? onSubmitted,
}) {
  return Builder(
    builder: (context) {
      final colors = context.earnColors;
      return TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autocorrect: false,
          enableSuggestions: !obscure,
          autofillHints: autofillHints,
          onSubmitted: onSubmitted,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: colors.textPrimary),
          decoration: InputDecoration(
            filled: true,
            fillColor: colors.surface,
            hintText: hint,
            hintStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: colors.textSecondary),
            prefixIcon: prefixWidget != null
                ? SizedBox(width: 48, child: Center(child: prefixWidget))
                : (icon != null ? Icon(icon, color: colors.textSecondary, size: 22) : null),
            prefixIconConstraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            suffixIcon: suffix != null ? Padding(padding: const EdgeInsets.only(right: 14), child: suffix) : null,
            suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: colors.border, width: 1.1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 17),
          ),
        );
    },
  );
}

Widget authGradientButton({required String label, required bool loading, required VoidCallback? onTap}) {
  return Container(
    width: double.infinity,
    height: 54,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(14),
      gradient: const LinearGradient(
        colors: EarnTubeBrand.buttonGradient,
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
      boxShadow: [
        BoxShadow(color: EarnTubeBrand.red.withOpacity(0.18), blurRadius: 10, offset: const Offset(0, 4)),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Center(
          child: loading
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text(label, style: const TextStyle(color: Colors.white, fontSize: 16.5, fontWeight: FontWeight.w700, letterSpacing: 0.2)),
        ),
      ),
    ),
  );
}

Widget authOrDivider(EarnTubeColors colors, String label) {
  return Row(
    children: [
      Expanded(child: Divider(color: colors.border, thickness: 1)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Text(label, style: TextStyle(fontSize: 13.5, color: colors.textSecondary)),
      ),
      Expanded(child: Divider(color: colors.border, thickness: 1)),
    ],
  );
}

Widget authSocialButton({
  required EarnTubeColors colors,
  required Widget icon,
  required String label,
  required VoidCallback onTap,
}) {
  return Container(
    width: double.infinity,
    height: 54,
    decoration: BoxDecoration(
      color: colors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: colors.border, width: 1.2),
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(left: 18, child: icon),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 54),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: colors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class GoogleMark extends StatelessWidget {
  const GoogleMark({super.key});
  @override
  Widget build(BuildContext context) => ClipOval(
        child: Image.asset(
          'assets/images/google.png',
          width: 24,
          height: 24,
          fit: BoxFit.cover,
        ),
      );
}

class FacebookMark extends StatelessWidget {
  const FacebookMark({super.key});
  @override
  Widget build(BuildContext context) => ClipOval(
        child: Transform.scale(
          scale: 1.65,
          child: Image.asset(
            'assets/images/facebook.png',
            width: 24,
            height: 24,
            fit: BoxFit.cover,
          ),
        ),
      );
}
