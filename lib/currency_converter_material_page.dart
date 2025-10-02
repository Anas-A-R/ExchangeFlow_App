import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../models/currency.dart';
import '../providers/currency_provider.dart';
import '../providers/theme_provider.dart';
import '../services/currency_service.dart';
import '../theme/app_theme.dart';
import '../widgets/currency_card.dart';
import '../widgets/amount_input_field.dart';
import '../widgets/conversion_result_card.dart';

class CurrencyConverterMaterialPage extends StatefulWidget {
  const CurrencyConverterMaterialPage({super.key});

  @override
  State<CurrencyConverterMaterialPage> createState() =>
      _CurrencyConverterMaterialPageState();
}

class _CurrencyConverterMaterialPageState
    extends State<CurrencyConverterMaterialPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CurrencyProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.primaryColor.withOpacity(0.1),
                  AppTheme.secondaryColor.withOpacity(0.1),
                  AppTheme.accentColor.withOpacity(0.1),
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _buildAppBar(context, provider),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildConverterTab(context, provider),
                        _buildCurrencyListTab(context, provider),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          floatingActionButton: _buildFloatingActionButton(context, provider),
        );
      },
    );
  }

  Widget _buildAppBar(BuildContext context, CurrencyProvider provider) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ExchangeFlow',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.1),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.trending_up,
                            size: 16,
                            color: AppTheme.successColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Live exchange rates',
                            style: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.successColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ).animate().fadeIn(duration: 800.ms, delay: 200.ms),
                    ],
                  ),
                  Row(
                    children: [
                      // Dark mode toggle
                      Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: IconButton(
                          onPressed: () => themeProvider.toggleTheme(),
                          icon: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Icon(
                              themeProvider.isDarkMode
                                  ? Icons.light_mode
                                  : Icons.dark_mode,
                              key: ValueKey(themeProvider.isDarkMode),
                              color:
                                  themeProvider.isDarkMode
                                      ? Colors.orange
                                      : Colors.indigo,
                            ),
                          ),
                          tooltip:
                              'Toggle theme (${themeProvider.currentThemeName})',
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Refresh button
                      Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: IconButton(
                          onPressed: () => provider.refreshRates(),
                          icon: const Icon(Icons.refresh),
                          tooltip: 'Refresh rates',
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Menu button
                      Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert),
                          onSelected: (value) {
                            if (value == 'history') {
                              _showHistoryDialog(context, provider);
                            } else if (value == 'settings') {
                              _showSettingsDialog(context, themeProvider);
                            }
                          },
                          itemBuilder:
                              (context) => [
                                const PopupMenuItem(
                                  value: 'history',
                                  child: Row(
                                    children: [
                                      Icon(Icons.history),
                                      SizedBox(width: 8),
                                      Text('History'),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'settings',
                                  child: Row(
                                    children: [
                                      Icon(Icons.settings),
                                      SizedBox(width: 8),
                                      Text('Settings'),
                                    ],
                                  ),
                                ),
                              ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TabBar(
                  // indicatorColor: Colors.transparent,
                  dividerColor: Colors.transparent,
                  controller: _tabController,
                  indicator: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.white,
                  unselectedLabelColor:
                      Theme.of(context).textTheme.bodyMedium?.color,
                  tabs: const [Tab(text: 'Converter'), Tab(text: 'Currencies')],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildConverterTab(BuildContext context, CurrencyProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Quick amount buttons
          _buildQuickAmountButtons(provider),

          const SizedBox(height: 20),

          // Amount input
          AmountInputField(
            amount: provider.amount,
            onChanged: provider.setAmount,
            hintText: 'Enter amount',
            label: 'Amount to Convert',
            isLoading: provider.isLoading,
            error: provider.error,
          ),

          const SizedBox(height: 24),

          // From currency selection
          _buildCurrencySelector(
            context,
            'From',
            provider.fromCurrency,
            (currency) => provider.setFromCurrency(currency),
          ),

          const SizedBox(height: 16),

          // Swap button
          _buildSwapButton(context, provider),

          const SizedBox(height: 16),

          // To currency selection
          _buildCurrencySelector(
            context,
            'To',
            provider.toCurrency,
            (currency) => provider.setToCurrency(currency),
          ),

          const SizedBox(height: 24),

          // Conversion result card
          ConversionResultCard(
            fromCurrency: provider.fromCurrency,
            toCurrency: provider.toCurrency,
            amount: provider.amount,
            convertedAmount: provider.convertedAmount,
            isLoading: provider.isLoading,
            error: provider.error,
            onSwap: provider.swapCurrencies,
          ),

          const SizedBox(height: 24),

          // Action buttons
          _buildActionButtons(context, provider),

          const SizedBox(height: 100), // Space for FAB
        ],
      ),
    );
  }

  Widget _buildQuickAmountButtons(CurrencyProvider provider) {
    final quickAmounts = [1, 10, 50, 100, 500, 1000];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.flash_on, size: 20, color: AppTheme.accentColor),
            const SizedBox(width: 8),
            Text(
              'Quick Amounts',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.accentColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children:
              quickAmounts.map((amount) {
                final isSelected = provider.amount == amount.toDouble();
                return GestureDetector(
                  onTap: () {
                    provider.setAmount(amount.toDouble());
                    HapticFeedback.lightImpact();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppTheme.primaryGradient : null,
                      color: isSelected ? null : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color:
                            isSelected
                                ? Colors.transparent
                                : Colors.grey.withOpacity(0.2),
                        width: 1.5,
                      ),
                      boxShadow:
                          isSelected
                              ? [
                                BoxShadow(
                                  color: AppTheme.primaryColor.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                              : [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (amount >= 100) ...[
                          Icon(
                            Icons.attach_money,
                            size: 16,
                            color:
                                isSelected
                                    ? Colors.white
                                    : AppTheme.accentColor,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          amount >= 1000
                              ? '${(amount / 1000).toStringAsFixed(0)}K'
                              : amount.toString(),
                          style: TextStyle(
                            color:
                                isSelected
                                    ? Colors.white
                                    : Theme.of(
                                      context,
                                    ).textTheme.bodyMedium?.color,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildSwapButton(BuildContext context, CurrencyProvider provider) {
    return Center(
          child: GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              provider.swapCurrencies();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(Icons.swap_vert, color: Colors.white, size: 28),
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 500.ms)
        .scale(begin: const Offset(0.8, 0.8))
        .then()
        .shimmer(duration: 2000.ms, delay: 1000.ms);
  }

  Widget _buildActionButtons(BuildContext context, CurrencyProvider provider) {
    return Column(
      children: [
        // Add to History button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed:
                provider.amount > 0 &&
                        provider.convertedAmount > 0 &&
                        !provider.isLoading
                    ? () {
                      HapticFeedback.lightImpact();
                      provider.addToHistory();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.white),
                              SizedBox(width: 8),
                              Text('Conversion added to history'),
                            ],
                          ),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: AppTheme.successColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    }
                    : null,
            icon: const Icon(Icons.history),
            label: const Text('Add to History'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.successColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
              shadowColor: AppTheme.successColor.withOpacity(0.3),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Clear button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed:
                provider.amount > 0
                    ? () {
                      HapticFeedback.lightImpact();
                      provider.setAmount(0);
                    }
                    : null,
            icon: const Icon(Icons.clear_all),
            label: const Text('Clear Amount'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.grey.shade600,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              side: BorderSide(color: Colors.grey.withOpacity(0.3), width: 1.5),
            ),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildCurrencyListTab(
    BuildContext context,
    CurrencyProvider provider,
  ) {
    final currencies = CurrencyService.getPopularCurrencies();

    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.all(20),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search currencies...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (value) {
              // TODO: Implement search functionality
            },
          ),
        ),

        // Currency list
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: currencies.length,
            itemBuilder: (context, index) {
              final currency = currencies[index];
              return CurrencyCard(
                currency: currency,
                isSelected:
                    currency.code == provider.fromCurrency.code ||
                    currency.code == provider.toCurrency.code,
                isFavorite: provider.isFavorite(currency.code),
                onTap: () {
                  // TODO: Show currency details or quick convert
                },
                onFavoriteToggle: () => provider.toggleFavorite(currency.code),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCurrencySelector(
    BuildContext context,
    String title,
    Currency selectedCurrency,
    Function(Currency) onCurrencySelected,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              title == 'From' ? Icons.arrow_upward : Icons.arrow_downward,
              size: 18,
              color: AppTheme.accentColor,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.accentColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            _showCurrencyPicker(context, selectedCurrency, onCurrencySelected);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.grey.withOpacity(0.2),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primaryColor.withOpacity(0.1),
                        AppTheme.secondaryColor.withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.primaryColor.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      selectedCurrency.flag,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedCurrency.code,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        selectedCurrency.name,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    color: AppTheme.accentColor,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildFloatingActionButton(
    BuildContext context,
    CurrencyProvider provider,
  ) {
    return FloatingActionButton.extended(
          onPressed: () {
            HapticFeedback.mediumImpact();
            provider.swapCurrencies();
          },
          icon: const Icon(Icons.swap_horiz),
          label: const Text('Swap Currencies'),
          backgroundColor: AppTheme.accentColor,
          foregroundColor: Colors.white,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        )
        .animate()
        .fadeIn(duration: 600.ms)
        .scale(begin: const Offset(0.8, 0.8))
        .then()
        .shimmer(duration: 3000.ms, delay: 2000.ms);
  }

  void _showCurrencyPicker(
    BuildContext context,
    Currency selectedCurrency,
    Function(Currency) onCurrencySelected,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            height: MediaQuery.of(context).size.height * 0.8,
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Select Currency',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: CurrencyService.getPopularCurrencies().length,
                    itemBuilder: (context, index) {
                      final currency =
                          CurrencyService.getPopularCurrencies()[index];
                      return CurrencyCard(
                        currency: currency,
                        isSelected: currency.code == selectedCurrency.code,
                        isFavorite: false,
                        onTap: () {
                          onCurrencySelected(currency);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
    );
  }

  void _showHistoryDialog(BuildContext context, CurrencyProvider provider) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Conversion History'),
            content: SizedBox(
              width: double.maxFinite,
              height: 400,
              child:
                  provider.conversionHistory.isEmpty
                      ? const Center(child: Text('No conversion history yet'))
                      : ListView.builder(
                        itemCount: provider.conversionHistory.length,
                        itemBuilder: (context, index) {
                          final pair = provider.conversionHistory[index];
                          final formatter = DateFormat('MMM dd, HH:mm');
                          return ListTile(
                            leading: Text(pair.from.flag),
                            title: Text(
                              '${pair.from.code} → ${pair.to.code}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(formatter.format(pair.timestamp)),
                            trailing: Text(
                              '${pair.amount.toStringAsFixed(2)} → ${pair.convertedAmount.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          );
                        },
                      ),
            ),
            actions: [
              if (provider.conversionHistory.isNotEmpty)
                TextButton(
                  onPressed: () {
                    provider.clearHistory();
                    Navigator.pop(context);
                  },
                  child: const Text('Clear All'),
                ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  void _showSettingsDialog(BuildContext context, ThemeProvider themeProvider) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Row(
              children: [
                Icon(Icons.settings, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text('Settings'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Theme Settings
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.grey.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Appearance',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          themeProvider.isDarkMode
                              ? Icons.dark_mode
                              : Icons.light_mode,
                          color: AppTheme.primaryColor,
                        ),
                        title: const Text('Theme Mode'),
                        subtitle: Text(themeProvider.currentThemeName),
                        trailing: DropdownButton<ThemeMode>(
                          value: themeProvider.themeMode,
                          items: const [
                            DropdownMenuItem(
                              value: ThemeMode.light,
                              child: Text('Light'),
                            ),
                            DropdownMenuItem(
                              value: ThemeMode.dark,
                              child: Text('Dark'),
                            ),
                            DropdownMenuItem(
                              value: ThemeMode.system,
                              child: Text('System'),
                            ),
                          ],
                          onChanged: (ThemeMode? newValue) {
                            if (newValue != null) {
                              themeProvider.setThemeMode(newValue);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Other Settings
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.grey.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notifications',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          Icons.notifications,
                          color: AppTheme.warningColor,
                        ),
                        title: const Text('Rate Alerts'),
                        subtitle: const Text('Get notified about rate changes'),
                        trailing: Switch(
                          value: false,
                          onChanged: (value) {
                            // TODO: Implement notifications
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Notifications feature coming soon!',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryColor,
                ),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }
}
