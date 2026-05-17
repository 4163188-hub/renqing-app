import 'package:flutter/material.dart';
import 'package:renqing_app/constants/app_theme.dart';

class SearchInput extends StatefulWidget {
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;

  const SearchInput({
    super.key,
    required this.onChanged,
    this.controller,
  });

  @override
  State<SearchInput> createState() => _SearchInputState();
}

class _SearchInputState extends State<SearchInput> {
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _hasText = widget.controller?.text.isNotEmpty ?? false;
    widget.controller?.addListener(_onTextChange);
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onTextChange);
    super.dispose();
  }

  void _onTextChange() {
    final hasText = widget.controller?.text.isNotEmpty ?? false;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spaceMd,
        vertical: 4,
      ),
      child: TextField(
        controller: widget.controller,
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          hintText: '搜索姓名...',
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: _hasText
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    widget.controller?.clear();
                    widget.onChanged('');
                  },
                )
              : null,
          isDense: true,
        ),
      ),
    );
  }
}
