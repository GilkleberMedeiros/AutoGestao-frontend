import "package:flutter/material.dart";

class RedirectLinkButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;

  const RedirectLinkButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  State<RedirectLinkButton> createState() => _RedirectLinkButtonState();
}

class _RedirectLinkButtonState extends State<RedirectLinkButton> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: widget.onPressed,
      onFocusChange: (hasFocus) => setState(() => _isFocused = hasFocus),
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero, // Pequeno padding para o underline
        minimumSize: const Size(0, 0),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: Colors.transparent,
        overlayColor: Colors.transparent,
      ),
      child: Text(
        widget.text,
        style: TextStyle(
          color: Color(0xFF56CCF2),
          fontSize: 14,
          fontWeight: FontWeight.w500,
          decoration: _isFocused
              ? TextDecoration.underline
              : TextDecoration.none,
          decorationColor: Color(0xFF56CCF2),
          decorationThickness: 2,
          decorationStyle: TextDecorationStyle.solid,
        ),
      ),
    );
  }
}
