import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../data/sample_tools.dart';
import '../models/booking_model.dart';
import '../models/notification_model.dart';
import '../models/tool_model.dart';
import '../models/user_model.dart';
import '../models/user_role.dart';
import '../services/background_service.dart';
import '../services/booking_service.dart';
import '../services/location_service.dart';
import '../services/notification_manager.dart';
import '../services/notification_service.dart';
import '../services/tool_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../utils/session_manager.dart';
import '../widgets/category_card.dart';
import '../widgets/dashboard_tool_card.dart';
import '../widgets/search_bar.dart';
import 'my_rentals_screen.dart';
import 'nearby_tools_screen.dart';
import 'notification_history_screen.dart';
import 'profile_screen.dart';
import 'tool_details_screen.dart';
import 'tool_listing_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentTab = 0;
  final TextEditingController _searchCtrl = TextEditingController();

  bool _loading = true;
  List<ToolModel> _tools = [];
  List<BookingModel> _bookings = [];
  List<AppNotification> _notifications = [];

  // Experiment 5: Multi-threading state
  bool _processingCatalog = false;
  bool _analyzingImage = false;
  ToolProcessingSummary? _processingSummary;
  ImageAnalysisResult? _imageAnalysis;

  // Experiment 6: GPS location state
  bool _loadingLocation = false;
  LocationResult _locationResult =
      const LocationResult(status: LocationStatus.idle);
  List<NearbyToolItem> _nearbyTools = [];

  // Experiment 7: Foreground alert listener
  StreamSubscription<AppNotification>? _alertSub;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
    _alertSub = NotificationManager.instance.alertStream.listen((alert) {
      if (!mounted) return;
      final exists = _notifications.any((n) => n.id == alert.id);
      if (!exists) {
        setState(() => _notifications.insert(0, alert));
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.primaryDark,
          content: Text('${alert.title}: ${alert.message}',
              maxLines: 2, overflow: TextOverflow.ellipsis),
          action: SnackBarAction(
            label: 'VIEW',
            textColor: Colors.white,
            onPressed: _openNotificationHistory,
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _alertSub?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    final userId = SessionManager.instance.currentUser?.id ?? 'guest_user';
    setState(() => _loading = true);

    List<ToolModel> tools = sampleTools;
    List<BookingModel> bookings = [];
    List<AppNotification> notifications = [];

    try {
      tools = await ToolService.fetchTools();
    } catch (_) {
      tools = sampleTools;
    }

    try {
      bookings = await BookingService.fetchUserBookings(userId);
    } catch (_) {}

    try {
      notifications = await NotificationService.fetchNotifications(userId);
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _tools = tools;
      _bookings = bookings;
      _notifications = notifications;
      _loading = false;
    });

    if (_locationResult.hasCoordinates) {
      _updateNearbyList(_locationResult);
    }
  }

  Future<void> _runBackgroundCatalogProcessing() async {
    if (_processingCatalog) return;
    setState(() => _processingCatalog = true);
    final source = _tools.isEmpty ? sampleTools : _tools;
    final summary = await BackgroundService.processToolCatalog(
      source,
      targetCount: 5000,
    );
    if (!mounted) return;
    setState(() {
      _processingSummary = summary;
      _processingCatalog = false;
    });
  }

  Future<void> _runBackgroundImageAnalysis() async {
    if (_analyzingImage) return;
    setState(() => _analyzingImage = true);
    final result = await BackgroundService.analyzeToolImageData();
    if (!mounted) return;
    setState(() {
      _imageAnalysis = result;
      _analyzingImage = false;
    });
  }

  Future<void> _fetchUserLocation() async {
    if (_loadingLocation) return;
    setState(() => _loadingLocation = true);
    final loc = await LocationService.getCurrentLocation();
    if (!mounted) return;
    setState(() {
      _locationResult = loc;
      _loadingLocation = false;
    });
    if (loc.hasCoordinates) {
      _updateNearbyList(loc);
    }
  }

  void _applyDemoLocation() {
    final demo = LocationService.demoFallbackLocation();
    setState(() => _locationResult = demo);
    _updateNearbyList(demo);
  }

  void _updateNearbyList(LocationResult loc) {
    if (!loc.hasCoordinates) return;
    final list = LocationService.findNearbyTools(
      tools: _tools.isEmpty ? sampleTools : _tools,
      userLat: loc.latitude!,
      userLng: loc.longitude!,
      onlyAvailable: true,
    );
    setState(() => _nearbyTools = list.take(3).toList());
  }

  void _openNearbyTools() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NearbyToolsScreen(
          initialLocation:
              _locationResult.hasCoordinates ? _locationResult : null,
          initialTools: _tools.isEmpty ? sampleTools : _tools,
        ),
      ),
    );
  }

  void _openNotificationHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationHistoryScreen()),
    ).then((_) => _loadDashboardData());
  }

  void _openToolListing({String query = '', String category = 'All'}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ToolListingScreen(
          initialQuery: query,
          initialCategory: category,
        ),
      ),
    ).then((_) => _loadDashboardData());
  }

  void _openToolDetails(ToolModel tool) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ToolDetailsScreen(tool: tool)),
    ).then((_) => _loadDashboardData());
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) => !n.isRead).length;

    final pages = [
      _buildDashboardHome(unreadCount),
      const ToolListingScreen(embedded: true),
      const MyRentalsScreen(embedded: true),
      const ProfileScreen(embedded: true),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      body: pages[_currentTab],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(18),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentTab,
          onTap: (index) => setState(() => _currentTab = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: AppTheme.primary,
          unselectedItemColor: AppTheme.textGrey,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.build_circle_outlined),
              label: 'Tools',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              label: 'My Rentals',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardHome(int unreadCount) {
    final user = SessionManager.instance.currentUser ??
        const UserModel(
          id: 'guest_user',
          name: 'User',
          email: 'user@gearshare.app',
          phone: '9876543210',
        );

    final availableTools =
        _tools.where((t) => t.isAvailable).take(4).toList();
    final activeRentals = _bookings
        .where((b) => b.bookingStatus != 'Cancelled' && b.returnStatus != 'Returned')
        .length;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: RefreshIndicator(
            onRefresh: _loadDashboardData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _headerBar(user, unreadCount),
                  _welcomeBanner(user, availableTools.length, activeRentals),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: GearSearchBar(
                      controller: _searchCtrl,
                      onSubmitted: (q) => _openToolListing(query: q),
                      onFilterTap: () =>
                          _openToolListing(query: _searchCtrl.text),
                    ),
                  ),
                  _sectionHeader(
                    'Browse Categories',
                    action: 'See all',
                    onAction: () => _openToolListing(),
                  ),
                  SizedBox(
                    height: 104,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: sampleCategories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 14),
                      itemBuilder: (_, i) => CategoryCard(
                        name: sampleCategories[i].name,
                        imageUrl: sampleCategories[i].imageUrl,
                        icon: sampleCategories[i].icon,
                        onTap: () => _openToolListing(
                          category: sampleCategories[i].name,
                        ),
                      ),
                    ),
                  ),
                  _quickStatsRow(
                    availableCount: _tools.where((t) => t.isAvailable).length,
                    rentalsCount: activeRentals,
                    bookingsCount: _bookings.length,
                  ),
                  _sectionHeader(
                    'Available Tools',
                    action: 'View all',
                    onAction: () => _openToolListing(),
                  ),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 780
                            ? 3
                            : (constraints.maxWidth >= 420 ? 2 : 1);
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: availableTools.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            mainAxisExtent: 260,
                          ),
                          itemBuilder: (_, i) => DashboardToolCard(
                            tool: availableTools[i],
                            onViewDetails: () =>
                                _openToolDetails(availableTools[i]),
                          ),
                        );
                      },
                    ),
                  _sectionHeader(
                    'Background Processing',
                    action: 'Exp 5 • Isolates',
                    onAction: _runBackgroundCatalogProcessing,
                  ),
                  _backgroundProcessingSection(),
                  _sectionHeader(
                    'Nearby Tools (GPS)',
                    action: 'Explore all',
                    onAction: _openNearbyTools,
                  ),
                  _nearbyToolsGpsSection(),
                  _sectionHeader(
                    'My Rentals & Bookings',
                    action: 'Manage',
                    onAction: () => setState(() => _currentTab = 2),
                  ),
                  _recentBookingsSection(),
                  _sectionHeader(
                    'Recent Activities',
                    action: 'Notification History',
                    onAction: _openNotificationHistory,
                  ),
                  _recentActivitiesSection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _headerBar(UserModel user, int unreadCount) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppTheme.primary,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.build_rounded, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'GearShare',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                  ),
                ),
                Text(
                  user.location,
                  style: const TextStyle(fontSize: 12, color: AppTheme.textGrey),
                ),
              ],
            ),
          ),
          Stack(
            children: [
              IconButton(
                onPressed: _openNotificationHistory,
                icon: const Icon(Icons.notifications_none_rounded,
                    color: AppTheme.textDark),
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      unreadCount > 9 ? '9+' : '$unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () => setState(() => _currentTab = 3),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: AppTheme.primaryLight,
              child: Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : 'G',
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _welcomeBanner(
      UserModel user, int availableCount, int activeRentals) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [user.role.color, AppTheme.primaryDark],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back, ${user.name}!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${user.role.label} Dashboard • $availableCount tools ready nearby • $activeRentals active rental(s)',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickStatsRow({
    required int availableCount,
    required int rentalsCount,
    required int bookingsCount,
  }) {
    Widget statCard(
        String value, String label, IconData icon, VoidCallback onTap) {
      return Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              children: [
                Icon(icon, color: AppTheme.primary, size: 22),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textGrey,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Row(
        children: [
          statCard('$availableCount', 'Available Tools',
              Icons.handyman_outlined, () => _openToolListing()),
          const SizedBox(width: 10),
          statCard('$rentalsCount', 'My Rentals', Icons.schedule_rounded,
              () => setState(() => _currentTab = 2)),
          const SizedBox(width: 10),
          statCard('$bookingsCount', 'My Bookings', Icons.receipt_long_outlined,
              () => setState(() => _currentTab = 2)),
        ],
      ),
    );
  }

  Widget _recentBookingsSection() {
    if (_bookings.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: AppTheme.primary),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'No active bookings yet. Pick a tool to get started!',
                style: TextStyle(color: AppTheme.textGrey, fontSize: 13),
              ),
            ),
            TextButton(
              onPressed: () => _openToolListing(),
              child: const Text('Explore'),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _bookings.take(3).length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final b = _bookings[i];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Row(
            children: [
              const Icon(Icons.build_circle, color: AppTheme.primary, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      b.toolName,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    Text(
                      '${DateFormatter.formatDate(b.rentalDate)} → ${DateFormatter.formatDate(b.returnDate)}',
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textGrey),
                    ),
                  ],
                ),
              ),
              Text(
                '₹${b.totalPrice.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _recentActivitiesSection() {
    if (_notifications.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: const Text(
          'Your booking confirmations, rental reminders, and return alerts will appear here.',
          style: TextStyle(color: AppTheme.textGrey, fontSize: 13),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _notifications.take(3).length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final n = _notifications[i];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Row(
            children: [
              const Icon(Icons.notifications_active_outlined,
                  color: AppTheme.primary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    Text(
                      n.message,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textGrey),
                    ),
                  ],
                ),
              ),
              Text(
                DateFormatter.timeAgo(n.createdAt),
                style: const TextStyle(fontSize: 11, color: AppTheme.textGrey),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _backgroundProcessingSection() {
    final summary = _processingSummary;
    final img = _imageAnalysis;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.memory_rounded,
                    color: AppTheme.primaryDark, size: 22),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Multi-Threaded Tool Analytics',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: AppTheme.textDark,
                      ),
                    ),
                    Text(
                      'Runs in background Isolate / compute() without blocking UI',
                      style: TextStyle(fontSize: 11, color: AppTheme.textGrey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed:
                    _processingCatalog ? null : _runBackgroundCatalogProcessing,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                icon: _processingCatalog
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.play_arrow_rounded, size: 18),
                label: Text(_processingCatalog
                    ? 'Processing...'
                    : 'Process 5,000 Tools'),
              ),
              OutlinedButton.icon(
                onPressed:
                    _analyzingImage ? null : _runBackgroundImageAnalysis,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryDark,
                  side: const BorderSide(color: AppTheme.primary),
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                icon: _analyzingImage
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.image_search_rounded, size: 18),
                label: Text(
                    _analyzingImage ? 'Analyzing...' : 'Analyze Image Data'),
              ),
            ],
          ),
          if (_processingCatalog || _analyzingImage) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(
              color: AppTheme.primary,
              backgroundColor: AppTheme.primaryLight,
            ),
          ],
          if (summary != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F9F4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Processed ${summary.totalProcessed} tools',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      Text(
                        '${summary.elapsedMs} ms • ${summary.executionMode}',
                        style: const TextStyle(
                            fontSize: 11, color: AppTheme.textGrey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      _miniMetric(
                          'Available', '${summary.availableCount}'),
                      _miniMetric('Avg Price',
                          '₹${summary.averagePricePerDay.toStringAsFixed(0)}/d'),
                      _miniMetric('Avg Rating',
                          summary.averageRating.toStringAsFixed(2)),
                      _miniMetric('Top Category', summary.topCategory),
                    ],
                  ),
                  if (summary.categoryBreakdown.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    ...summary.categoryBreakdown.take(3).map(
                          (cat) => Padding(
                            padding: const EdgeInsets.only(bottom: 5),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 92,
                                  child: Text(
                                    cat.category,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ),
                                Expanded(
                                  child: LinearProgressIndicator(
                                    value: (cat.sharePercent / 100.0)
                                        .clamp(0.0, 1.0),
                                    color: AppTheme.primary,
                                    backgroundColor: Colors.white,
                                    minHeight: 7,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${cat.count}',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                  ],
                ],
              ),
            ),
          ],
          if (img != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F9F7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.photo_filter_rounded,
                      color: AppTheme.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Image Scan (${img.pixelSamples} px, ${img.elapsedMs} ms): ${img.qualityLabel} • Brightness ${img.averageBrightness.toStringAsFixed(0)}% • Dominant ${img.dominantChannel}',
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textDark),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _miniMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 10, color: AppTheme.textGrey)),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppTheme.textDark,
          ),
        ),
      ],
    );
  }

  Widget _nearbyToolsGpsSection() {
    final loc = _locationResult;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.my_location_rounded,
                    color: AppTheme.primaryDark, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Location Information Card',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: AppTheme.textDark,
                      ),
                    ),
                    Text(
                      loc.hasCoordinates
                          ? '${loc.address} (${loc.latitude!.toStringAsFixed(4)}, ${loc.longitude!.toStringAsFixed(4)})'
                          : (loc.message.isNotEmpty
                              ? loc.message
                              : 'Fetch GPS location to discover nearby tools and distances.'),
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.textGrey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: _loadingLocation ? null : _fetchUserLocation,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                icon: _loadingLocation
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.gps_fixed_rounded, size: 18),
                label: Text(_loadingLocation ? 'Locating...' : 'Get GPS Location'),
              ),
              OutlinedButton.icon(
                onPressed: _openNearbyTools,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryDark,
                  side: const BorderSide(color: AppTheme.primary),
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                icon: const Icon(Icons.near_me_outlined, size: 18),
                label: const Text('Open Nearby Tools'),
              ),
              if (!loc.hasCoordinates)
                TextButton(
                  onPressed: _applyDemoLocation,
                  child: const Text('Use Demo GPS'),
                ),
            ],
          ),
          if (_nearbyTools.isNotEmpty) ...[
            const SizedBox(height: 12),
            ..._nearbyTools.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () => _openToolDetails(item.tool),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F9F7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.handyman_outlined,
                            color: AppTheme.primary, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${item.tool.name} • ${item.tool.location}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryLight,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '${item.distanceKm.toStringAsFixed(1)} km',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _sectionHeader(String title,
      {String? action, VoidCallback? onAction}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          if (action != null && onAction != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                action,
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
