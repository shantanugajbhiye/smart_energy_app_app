import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/appliance.dart';
import '../models/tariff.dart';
import '../services/energy_storage_service.dart';
import '../services/energy_calculation_service.dart';
import '../theme/app_theme.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/budget_gauge_card.dart';
import '../widgets/room_filter_chips.dart';
import '../widgets/appliance_card.dart';
import '../widgets/add_appliance_bottom_sheet.dart';
import '../widgets/tariff_config_dialog.dart';
import 'analytics_screen.dart';
import 'savings_simulator_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final EnergyStorageService storageService;
  final Function(bool isDark) onToggleTheme;
  final bool isDarkMode;

  const HomeScreen({
    super.key,
    required this.storageService,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTabIndex = 0;

  List<Appliance> _appliances = [];
  Tariff _tariff = Tariff();
  double _monthlyBudget = 2500.0;
  String _selectedRoom = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadData() {
    setState(() {
      _appliances = widget.storageService.loadAppliances();
      _tariff = widget.storageService.loadTariff();
      _monthlyBudget = widget.storageService.loadMonthlyBudget();
    });
  }

  void _saveAppliances() {
    widget.storageService.saveAppliances(_appliances);
  }

  void _saveTariff(Tariff newTariff) {
    setState(() => _tariff = newTariff);
    widget.storageService.saveTariff(newTariff);
  }

  void _saveBudget(double newBudget) {
    setState(() => _monthlyBudget = newBudget);
    widget.storageService.saveMonthlyBudget(newBudget);
  }

  void _addOrUpdateAppliance(Appliance appliance) {
    setState(() {
      final index = _appliances.indexWhere((a) => a.id == appliance.id);
      if (index >= 0) {
        _appliances[index] = appliance;
      } else {
        _appliances.add(appliance);
      }
    });
    _saveAppliances();
  }

  void _deleteAppliance(String id) {
    final deleted = _appliances.firstWhere((a) => a.id == id);
    setState(() {
      _appliances.removeWhere((a) => a.id == id);
    });
    _saveAppliances();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${deleted.name} removed'),
        backgroundColor: AppTheme.twitterBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: Colors.white,
          onPressed: () {
            setState(() {
              _appliances.add(deleted);
            });
            _saveAppliances();
          },
        ),
      ),
    );
  }

  void _clearAllData() {
    setState(() {
      _appliances.clear();
      _tariff = Tariff(mode: TariffMode.flat, flatRate: 8.0);
      _monthlyBudget = 2500.0;
    });
    widget.storageService.clearAllData();
  }

  void _openAddBottomSheet([Appliance? appliance]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardTheme.color,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => AddApplianceBottomSheet(
        initialAppliance: appliance,
        onSave: _addOrUpdateAppliance,
      ),
    );
  }

  void _openTariffDialog() {
    showDialog(
      context: context,
      builder: (context) => TariffConfigDialog(
        currentTariff: _tariff,
        onSave: _saveTariff,
      ),
    );
  }

  String _getTabTitle() {
    switch (_currentTabIndex) {
      case 0:
        return 'WattWatch';
      case 1:
        return 'Analytics';
      case 2:
        return 'Ways to Save';
      case 3:
        return 'Settings';
      default:
        return 'WattWatch';
    }
  }

  Widget _buildDashboardView(BuildContext context) {
    final isDark = widget.isDarkMode;
    final mutedTextColor =
        isDark ? AppTheme.darkMutedForeground : AppTheme.lightMutedForeground;

    final double totalDailyKwh =
        EnergyCalculationService.calculateTotalDailyKwh(_appliances);
    final double totalMonthlyKwh =
        EnergyCalculationService.calculateTotalMonthlyKwh(_appliances);
    final double totalMonthlyBill =
        EnergyCalculationService.calculateTotalMonthlyBill(_appliances, _tariff);

    final filteredAppliances = _appliances.where((app) {
      final matchesRoom = _selectedRoom == 'All' || app.room == _selectedRoom;
      final matchesSearch =
          app.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesRoom && matchesSearch;
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideScreen = constraints.maxWidth > 700;

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Professional Header
                    Text(
                      'Energy Dashboard',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? AppTheme.darkForeground
                            : AppTheme.lightForeground,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Real-time power consumption & cost tracking',
                      style: TextStyle(fontSize: 13, color: mutedTextColor),
                    ),
                    const SizedBox(height: 16),

                    // Top 3 Summary Cards
                    SizedBox(
                      height: 135,
                      child: Row(
                        children: [
                          Expanded(
                            child: DashboardCard(
                              title: "Today's Usage",
                              value: totalDailyKwh.toStringAsFixed(1),
                              unit: 'kWh',
                              icon: Icons.today,
                              gradientColors: const [
                                AppTheme.twitterBlue,
                                Color(0xFF3B82F6),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DashboardCard(
                              title: 'This Month',
                              value: totalMonthlyKwh.toStringAsFixed(0),
                              unit: 'kWh',
                              icon: Icons.calendar_month,
                              gradientColors: const [
                                AppTheme.twitterGreen,
                                Color(0xFF10B981),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DashboardCard(
                              title: 'Est. Monthly Bill',
                              value: '₹${totalMonthlyBill.toStringAsFixed(0)}',
                              unit: 'EST.',
                              icon: Icons.account_balance_wallet,
                              gradientColors: const [
                                Color(0xFFF59E0B),
                                Color(0xFFD97706),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.08),
                    const SizedBox(height: 16),

                    // Monthly Budget Gauge Card
                    BudgetGaugeCard(
                      currentBill: totalMonthlyBill,
                      monthlyBudget: _monthlyBudget,
                      onEditBudget: () {
                        setState(() => _currentTabIndex = 3);
                      },
                    ).animate().fadeIn(duration: 350.ms),
                    const SizedBox(height: 20),

                    // Appliance Header & Add Action
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'My Appliances (${filteredAppliances.length})',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? AppTheme.darkForeground
                                : AppTheme.lightForeground,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _openAddBottomSheet(),
                          icon: const Icon(Icons.add,
                              size: 18, color: AppTheme.twitterBlue),
                          label: const Text(
                            'Add Appliance',
                            style: TextStyle(
                              color: AppTheme.twitterBlue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Room Filter Chips
                    RoomFilterChips(
                      selectedRoom: _selectedRoom,
                      onRoomSelected: (room) =>
                          setState(() => _selectedRoom = room),
                    ),
                    const SizedBox(height: 12),

                    // Search Bar
                    TextField(
                      controller: _searchController,
                      onChanged: (val) => setState(() => _searchQuery = val),
                      decoration: InputDecoration(
                        hintText: 'Search appliances...',
                        prefixIcon: const Icon(Icons.search,
                            color: AppTheme.twitterBlue),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // Empty State Handling
            if (filteredAppliances.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: 40, horizontal: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _searchQuery.isNotEmpty || _selectedRoom != 'All'
                            ? Icons.search_off
                            : Icons.power_outlined,
                        size: 64,
                        color: mutedTextColor.withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _searchQuery.isNotEmpty || _selectedRoom != 'All'
                            ? 'No appliances found matching filters'
                            : 'Add your first appliance to start tracking your energy',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: mutedTextColor,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (_searchQuery.isEmpty && _selectedRoom == 'All')
                        ElevatedButton.icon(
                          onPressed: () => _openAddBottomSheet(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.twitterBlue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          icon: const Icon(Icons.add),
                          label: const Text('Add Your First Appliance',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: isWideScreen
                    ? SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisExtent: 185,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final app = filteredAppliances[index];
                            return ApplianceCard(
                              appliance: app,
                              tariff: _tariff,
                              totalMonthlyKwh: totalMonthlyKwh,
                              onEdit: () => _openAddBottomSheet(app),
                              onDelete: () => _deleteAppliance(app.id),
                            );
                          },
                          childCount: filteredAppliances.length,
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final app = filteredAppliances[index];
                            return ApplianceCard(
                              appliance: app,
                              tariff: _tariff,
                              totalMonthlyKwh: totalMonthlyKwh,
                              onEdit: () => _openAddBottomSheet(app),
                              onDelete: () => _deleteAppliance(app.id),
                            ).animate().fadeIn(
                                  duration: 250.ms,
                                  delay: (index * 30).ms,
                                );
                          },
                          childCount: filteredAppliances.length,
                        ),
                      ),
              ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 90),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tariffBadgeText = _tariff.mode == TariffMode.flat
        ? '₹${_tariff.flatRate.toStringAsFixed(1)}/u'
        : 'Tiered';

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: Row(
          children: [
            // Dark Mode Logo vs Light Mode Logo
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                widget.isDarkMode
                    ? 'assets/images/logo_dark.png'
                    : 'assets/images/logo_light.png',
                width: 30,
                height: 30,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _getTabTitle(),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          // Rate config badge
          InkWell(
            onTap: _openTariffDialog,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(
                color: AppTheme.twitterBlue.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.twitterBlue.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tariffBadgeText,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.twitterBlue,
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.edit,
                    size: 12,
                    color: AppTheme.twitterBlue,
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            padding: const EdgeInsets.all(8),
            constraints: const BoxConstraints(),
            onPressed: () => widget.onToggleTheme(!widget.isDarkMode),
            icon: Icon(
              widget.isDarkMode
                  ? Icons.wb_sunny_rounded
                  : Icons.dark_mode_rounded,
              color: widget.isDarkMode
                  ? AppTheme.twitterGold
                  : AppTheme.twitterBlue,
              size: 20,
            ),
            tooltip: widget.isDarkMode ? 'Light Mode' : 'Dark Mode',
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: IndexedStack(
        index: _currentTabIndex,
        children: [
          _buildDashboardView(context),
          AnalyticsScreen(appliances: _appliances, tariff: _tariff),
          SavingsSimulatorScreen(
            appliances: _appliances,
            tariff: _tariff,
            onUpdateAppliance: _addOrUpdateAppliance,
          ),
          SettingsScreen(
            storageService: widget.storageService,
            currentTariff: _tariff,
            currentBudget: _monthlyBudget,
            isDarkMode: widget.isDarkMode,
            appliances: _appliances,
            onUpdateTariff: _saveTariff,
            onUpdateBudget: _saveBudget,
            onToggleTheme: widget.onToggleTheme,
            onClearAllData: _clearAllData,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTabIndex,
        onDestinationSelected: (index) =>
            setState(() => _currentTabIndex = index),
        indicatorColor: AppTheme.twitterBlue.withValues(alpha: 0.18),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard, color: AppTheme.twitterBlue),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart, color: AppTheme.twitterBlue),
            label: 'Analytics',
          ),
          NavigationDestination(
            icon: Icon(Icons.savings_outlined),
            selectedIcon: Icon(Icons.savings, color: AppTheme.twitterBlue),
            label: 'Simulator',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings, color: AppTheme.twitterBlue),
            label: 'Settings',
          ),
        ],
      ),
      floatingActionButton: _currentTabIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => _openAddBottomSheet(),
              backgroundColor: AppTheme.twitterBlue,
              foregroundColor: Colors.white,
              elevation: 3,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30)),
              icon: const Icon(Icons.add),
              label: const Text(
                'Add Appliance',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
    );
  }
}
