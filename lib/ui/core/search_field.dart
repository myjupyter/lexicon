import 'package:material_ui/material_ui.dart';

class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.hint,
    this.focusNode,
    this.autofocus = false,
    this.leading,
    this.onChanged,
    this.onTapOutside,
    this.height = 56,
  });

  static const _lineHeight = 24.0;

  final TextEditingController controller;
  final String hint;
  final FocusNode? focusNode;
  final bool autofocus;
  final Widget? leading;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTapOutside;
  final double height;

  void _clear() {
    controller.clear();
    onChanged?.call('');
    focusNode?.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(height / 2),
      borderSide: BorderSide.none,
    );
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        autocorrect: false,
        textInputAction: TextInputAction.search,
        textAlignVertical: TextAlignVertical.center,
        style: theme.textTheme.bodyLarge,
        onChanged: onChanged,
        onTapOutside: (_) {
          FocusManager.instance.primaryFocus?.unfocus();
          onTapOutside?.call();
        },
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: theme.textTheme.bodyLarge?.copyWith(color: muted),
          filled: true,
          fillColor: theme.colorScheme.surfaceContainerHigh,
          hoverColor: Colors.transparent,
          isDense: true,
          visualDensity: VisualDensity.standard,
          constraints: BoxConstraints.tightFor(height: height),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 24,
            vertical: (height - _lineHeight) / 2,
          ),
          border: border,
          enabledBorder: border,
          focusedBorder: border,
          prefixIcon: leading,
          prefixIconColor: muted,
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.close),
                  onPressed: _clear,
                ),
        ),
      ),
    );
  }
}
