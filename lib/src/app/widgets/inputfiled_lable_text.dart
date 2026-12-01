import 'package:flutter/material.dart';

class InputfiledLableText extends StatelessWidget {
  final String text;
  final bool isRequired;
  const InputfiledLableText(this.text, {super.key, this.isRequired = false});

  @override
  Widget build(BuildContext context) => RichText(
    text: TextSpan(
      text: text,
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: Color(0xFF374151),
      ),
      children: isRequired
          ? const [
              TextSpan(
                text: ' *',
                style: TextStyle(color: Color(0xFFEF4444), fontSize: 12),
              ),
            ]
          : null,
    ),
    overflow: TextOverflow.ellipsis,
    maxLines: 1,
  );
}
