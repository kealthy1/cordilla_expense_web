import 'package:flutter/material.dart';

class KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const KpiCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  static const Color cordrilaPurple = Color(0xFF6F2DA8);
  static const Color cordrilaAmber = Color(0xFFF8B735);
  static const Color cordrilaTeal = Color(0xFF08AEB0);
  static const Color cordrilaRed = Color(0xFFC93409);
  static const Color cordrilaBlack = Color(0xFF231F20);
  static const Color cardBorder = Color(0xFFE8E2DA);

  Color get accentColor {
    final lowerTitle = title.toLowerCase();

    if (lowerTitle.contains('today')) {
      return cordrilaPurple;
    }

    if (lowerTitle.contains('yesterday')) {
      return cordrilaAmber;
    }

    if (lowerTitle.contains('week')) {
      return cordrilaTeal;
    }

    if (lowerTitle.contains('month')) {
      return cordrilaRed;
    }

    if (lowerTitle.contains('station')) {
      return cordrilaTeal;
    }

    if (lowerTitle.contains('categor')) {
      return cordrilaAmber;
    }

    if (lowerTitle.contains('entr')) {
      return cordrilaRed;
    }

    return cordrilaPurple;
  }

  @override
  Widget build(BuildContext context) {
    final color = accentColor;

    return Container(
      height: 118,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.045),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Positioned(
          //   right: -26,
          //   top: -28,
          //   child: Container(
          //     height: 86,
          //     width: 86,
          //     decoration: BoxDecoration(
          //       shape: BoxShape.circle,
          //       color: color.withOpacity(0.08),
          //     ),
          //   ),
          // ),
          // Positioned(
          //   right: 20,
          //   bottom: 18,
          //   child: Icon(
          //     icon,
          //     size: 42,
          //     color: color.withOpacity(0.08),
          //   ),
          // ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: cordrilaBlack,
                          fontSize: 21,
                          height: 1.1,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            top: 18,
            bottom: 18,
            child: Container(
              width: 4,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
