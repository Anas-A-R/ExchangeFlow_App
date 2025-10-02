import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/currency.dart';
import '../theme/app_theme.dart';

class CurrencyCard extends StatelessWidget {
  final Currency currency;
  final bool isSelected;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback? onFavoriteToggle;

  const CurrencyCard({
    super.key,
    required this.currency,
    required this.isSelected,
    required this.isFavorite,
    required this.onTap,
    this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          gradient:
              isSelected
                  ? AppTheme.primaryGradient
                  : LinearGradient(
                    colors: [theme.cardColor, theme.cardColor.withOpacity(0.8)],
                  ),
          borderRadius: BorderRadius.circular(16),
          border:
              isSelected
                  ? null
                  : Border.all(
                    color: isDark ? Colors.grey.shade600 : Colors.grey.shade300,
                    width: 1,
                  ),
          boxShadow: [
            if (isDark) AppTheme.darkCardShadow else AppTheme.cardShadow,
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Flag and Currency Code
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade700 : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    currency.flag,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Currency Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currency.code,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color:
                            isSelected
                                ? Colors.white
                                : theme.textTheme.titleMedium?.color,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      currency.name,
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            isSelected
                                ? Colors.white.withOpacity(0.8)
                                : theme.textTheme.bodyMedium?.color,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Rate and Favorite Button
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    currency.symbol,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color:
                          isSelected
                              ? Colors.white
                              : theme.textTheme.titleMedium?.color,
                    ),
                  ),
                  if (onFavoriteToggle != null) ...[
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: onFavoriteToggle,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color:
                              isFavorite
                                  ? Colors.amber.shade100
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          isFavorite ? Icons.star : Icons.star_border,
                          size: 16,
                          color:
                              isFavorite
                                  ? Colors.amber.shade600
                                  : (isSelected
                                      ? Colors.white.withOpacity(0.7)
                                      : Colors.grey.shade400),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideX(begin: 0.1);
  }
}
