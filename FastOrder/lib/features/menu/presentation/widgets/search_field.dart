import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/customer_theme.dart';

class SearchField extends StatefulWidget {
  const SearchField({super.key, required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(SearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.text = widget.value;
      _controller.selection = TextSelection.collapsed(
        offset: widget.value.length,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final hasText = _controller.text.isNotEmpty;

    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: CustomerTheme.sand,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CustomerTheme.border),
      ),
      child: TextField(
        controller: _controller,
        onChanged: (v) {
          widget.onChanged(v);
          setState(() {});
        },
        cursorColor: CustomerTheme.orange,
        style: GoogleFonts.poppins(
          color: CustomerTheme.ink,
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          prefixIcon: Icon(
            Icons.search_rounded,
            color: CustomerTheme.muted,
            size: 22,
          ),
          suffixIcon: hasText
              ? IconButton(
                  onPressed: _clear,
                  icon: Icon(
                    Icons.close_rounded,
                    color: CustomerTheme.muted,
                    size: 20,
                  ),
                  tooltip: 'Clear search',
                )
              : null,
          hintText: 'Search dishes…',
          hintStyle: GoogleFonts.poppins(
            color: CustomerTheme.muted,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}
