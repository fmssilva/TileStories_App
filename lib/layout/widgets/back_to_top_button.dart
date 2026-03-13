import 'package:flutter/material.dart';
import '../../design/design_system.dart';

/// Back-to-top button for scrollable content.
///
/// Styled with gold icon, gold-dim background and gold border
/// per the luxury design language.
///
/// USAGE: Added to Stack overlay on scrollable pages by LayoutManager.
class BackToTopButton extends StatelessWidget {
  final VoidCallback onPressed;

  const BackToTopButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Back to top',
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: context.goldDim,
            border: Border.all(color: context.goldBorder, width: 1),
            borderRadius: RadiusTokens.buttonRadius,
          ),
          child: Icon(
            Icons.arrow_upward_rounded,
            color: context.gold,
            size: 20,
          ),
        ),
      ),
    );
  }
}
