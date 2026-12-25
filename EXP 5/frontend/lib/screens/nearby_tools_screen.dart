import 'package:material_ui/material_ui.dart';
import '../data/sample_tools.dart';
import '../models/tool_model.dart';
import '../services/location_service.dart';
import '../services/tool_service.dart';
import '../theme/app_theme.dart';
import '../widgets/net_image.dart';
import '../widgets/status_badge.dart';
import 'tool_details_screen.dart';

/// Experiment 6: Nearby Tools screen powered by native GPS location (`geolocator`).
class NearbyToolsScreen extends StatefulWidget {
  final LocationResult? initialLocation;
  final List<ToolModel>? initialTools;

  const NearbyToolsScreen({
    super.key,
    this.initialLocation,
    this.initialTools,
  });

  @override
  State<NearbyToolsScreen> createState() => _NearbyToolsScreenState();
}

class _NearbyToolsScreenState extends State<NearbyToolsScreen> {
  bool _loadingLocation = false;
  bool _loadingTools = false;
  LocationResult _location = const LocationResult(status: LocationStatus.idle);
  List<ToolModel> _allTools = [];
  double? _selectedRadiusKm = 50; // null = All

  final List<double?> _radiusOptions = const [2, 5, 10, 50, null];

  @override
  void initState() {
    super.initState();
    _allTools = widget.initialTools ?? sampleTools;
    if (widget.initialLocation != null &&
        widget.initialLocation!.hasCoordinates) {
      _location = widget.initialLocation!;
    } else {
      _fetchLocation();
    }
    if (widget.initialTools == null) {
      _loadTools();
    }
  }

  Future<void> _loadTools() async {
    setState(() => _loadingTools = true);
    try {
      final fetched = await ToolService.fetchTools();
      if (!mounted) return;
      setState(() {
        _allTools = fetched.isEmpty ? sampleTools : fetched;
        _loadingTools = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _allTools = sampleTools;
        _loadingTools = false;
      });
    }
  }

  Future<void> _fetchLocation() async {
    setState(() => _loadingLocation = true);
    final res = await LocationService.getCurrentLocation();
    if (!mounted) return;
    setState(() {
      _location = res;
      _loadingLocation = false;
    });
  }

  void _useDemoLocation() {
    setState(() {
      _location = LocationService.demoFallbackLocation();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Demo Pollachi GPS coordinates applied for nearby tool sorting.',
        ),
      ),
    );
  }

  List<NearbyToolItem> get _nearbyTools {
    if (!_location.hasCoordinates) return [];
    return LocationService.findNearbyTools(
      tools: _allTools,
      userLat: _location.latitude!,
      userLng: _location.longitude!,
      maxRadiusKm: _selectedRadiusKm,
      onlyAvailable: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final nearby = _nearbyTools;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      appBar: AppBar(
        title: const Text(
          'Nearby Tools (GPS)',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh GPS',
            onPressed: _loadingLocation ? null : _fetchLocation,
            icon: const Icon(Icons.my_location_rounded, color: AppTheme.primary),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: RefreshIndicator(
              onRefresh: () async {
                await Future.wait([_fetchLocation(), _loadTools()]);
              },
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildLocationCard(),
                  const SizedBox(height: 16),
                  if (!_location.hasCoordinates && !_loadingLocation) ...[
                    _buildStatusActionBanner(),
                    const SizedBox(height: 16),
                  ],
                  if (_location.hasCoordinates) ...[
                    _buildRadiusFilterRow(),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Available Nearby (${nearby.length})',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textDark,
                          ),
                        ),
                        if (_loadingTools)
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (nearby.isEmpty)
                      _buildEmptyRadiusCard()
                    else
                      ...nearby.map(_buildNearbyToolCard),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLocationCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withAlpha(45),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(35),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Current GPS Location',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _loadingLocation
                          ? 'Acquiring satellite / GPS fix...'
                          : _location.hasCoordinates
                              ? _location.address
                              : 'Location not acquired yet',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (_loadingLocation)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (_location.hasCoordinates)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(24),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _coordItem(
                      'Latitude',
                      _location.latitude!.toStringAsFixed(5),
                    ),
                  ),
                  Container(width: 1, height: 28, color: Colors.white24),
                  Expanded(
                    child: _coordItem(
                      'Longitude',
                      _location.longitude!.toStringAsFixed(5),
                    ),
                  ),
                  if (_location.accuracyMeters != null) ...[
                    Container(width: 1, height: 28, color: Colors.white24),
                    Expanded(
                      child: _coordItem(
                        'Accuracy',
                        '±${_location.accuracyMeters!.toStringAsFixed(0)}m',
                      ),
                    ),
                  ],
                ],
              ),
            )
          else
            const Text(
              'Tap refresh to request location permission and fetch live GPS coordinates.',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: _loadingLocation ? null : _fetchLocation,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.primaryDark,
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                icon: const Icon(Icons.gps_fixed_rounded, size: 18),
                label: const Text('Update GPS'),
              ),
              if (!_location.isFallbackDemo)
                OutlinedButton.icon(
                  onPressed: _useDemoLocation,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white70),
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  icon: const Icon(Icons.explore_outlined, size: 18),
                  label: const Text('Use Demo Location'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _coordItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusActionBanner() {
    String title = 'Location Unavailable';
    IconData icon = Icons.location_off_rounded;
    VoidCallback? primaryAction = _fetchLocation;
    String primaryLabel = 'Try Again';

    switch (_location.status) {
      case LocationStatus.serviceDisabled:
        title = 'GPS / Location Services Disabled';
        icon = Icons.gps_off_rounded;
        primaryAction = LocationService.openLocationSettings;
        primaryLabel = 'Enable GPS';
        break;
      case LocationStatus.permissionDenied:
        title = 'Location Permission Denied';
        icon = Icons.lock_outline_rounded;
        primaryAction = _fetchLocation;
        primaryLabel = 'Grant Permission';
        break;
      case LocationStatus.permissionDeniedForever:
        title = 'Permission Permanently Denied';
        icon = Icons.settings_outlined;
        primaryAction = LocationService.openAppSettings;
        primaryLabel = 'Open App Settings';
        break;
      default:
        break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFE082)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFFE65100)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _location.message.isEmpty
                ? 'Enable location permission to see distance to tools near you.'
                : _location.message,
            style: const TextStyle(fontSize: 13, color: AppTheme.textGrey),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              ElevatedButton(
                onPressed: primaryAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE65100),
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                child: Text(primaryLabel),
              ),
              OutlinedButton(
                onPressed: _useDemoLocation,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                child: const Text('Preview with Demo GPS'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRadiusFilterRow() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _radiusOptions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, index) {
          final radius = _radiusOptions[index];
          final selected = _selectedRadiusKm == radius;
          final label = radius == null ? 'All Distances' : 'Within ${radius.toInt()} km';
          return ChoiceChip(
            label: Text(label),
            selected: selected,
            selectedColor: AppTheme.primaryLight,
            labelStyle: TextStyle(
              color: selected ? AppTheme.primaryDark : AppTheme.textDark,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 13,
            ),
            onSelected: (_) => setState(() => _selectedRadiusKm = radius),
          );
        },
      ),
    );
  }

  Widget _buildEmptyRadiusCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          const Icon(Icons.location_searching_rounded,
              size: 40, color: AppTheme.textGrey),
          const SizedBox(height: 8),
          const Text(
            'No available tools within this radius.',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Try increasing the search distance filter.',
            style: TextStyle(color: AppTheme.textGrey, fontSize: 13),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => setState(() => _selectedRadiusKm = null),
            child: const Text('Show All Distances'),
          ),
        ],
      ),
    );
  }

  Widget _buildNearbyToolCard(NearbyToolItem item) {
    final tool = item.tool;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ToolDetailsScreen(tool: tool)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 82,
                  height: 82,
                  child: NetImage(
                    url: tool.imageUrl,
                    fallbackIcon: tool.icon,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            tool.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.near_me_rounded,
                                  size: 12, color: AppTheme.primaryDark),
                              const SizedBox(width: 3),
                              Text(
                                '${item.distanceKm.toStringAsFixed(1)} km',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${tool.category} • ${tool.location}',
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textGrey),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          '₹${tool.pricePerDay.toStringAsFixed(0)}/day',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.star_rounded,
                            size: 15, color: Color(0xFFF59E0B)),
                        const SizedBox(width: 2),
                        Text(
                          '${tool.rating}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        StatusBadge.availability(tool.isAvailable),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
