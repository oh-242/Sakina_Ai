import 'dart:ui';
import 'package:flutter/material.dart';

class PillNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const PillNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final navBgColor = isDark ? const Color(0xFF1E293B).withValues(alpha: 0.7) : Colors.white.withValues(alpha: 0.7);
    final borderColor = isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1);
    final shadowColor = isDark ? Colors.black.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.05);

    return Container(
      margin: const EdgeInsetsDirectional.only(start: 20, end: 20, bottom: 30),
      height: 70,
      decoration: BoxDecoration(
        color: navBgColor,
        borderRadius: BorderRadius.circular(35),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(35),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavItem(context, Icons.home_outlined, 0, primaryColor),
              _buildNavItem(context, Icons.favorite_border, 1, primaryColor),
              _buildRadarItem(context, 2, primaryColor, isDark),
              _buildNavItem(context, Icons.person_outline, 3, primaryColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, int index, Color primaryColor) {
    final isSelected = selectedIndex == index;
    final unselectedColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);

    return GestureDetector(
      onTap: () => onItemSelected(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(10),
        child: Icon(
          icon,
          color: isSelected ? primaryColor : unselectedColor,
          size: 28,
        ),
      ),
    );
  }

  Widget _buildRadarItem(BuildContext context, int index, Color primaryColor, bool isDark) {
    final isSelected = selectedIndex == index;
    final unselectedColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
    final borderColor = isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1);
    final bgColor = isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05);

    return GestureDetector(
      onTap: () => onItemSelected(index),
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: bgColor,
          border: Border.all(
            color: isSelected ? primaryColor : borderColor,
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.5),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ]
              : [],
        ),
        child: Icon(
          Icons.radar,
          color: isSelected ? primaryColor : unselectedColor,
          size: 28,
        ),
      ),
    );
  }
}
