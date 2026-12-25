import 'package:material_ui/material_ui.dart';
import '../models/tool_model.dart';
import '../services/tool_service.dart';
import '../theme/app_theme.dart';
import '../widgets/dashboard_tool_card.dart';
import '../widgets/search_bar.dart';
import 'tool_details_screen.dart';

class ToolListingScreen extends StatefulWidget {
  final String initialQuery;
  final String initialCategory;
  final bool embedded;

  const ToolListingScreen({
    super.key,
    this.initialQuery = '',
    this.initialCategory = 'All',
    this.embedded = false,
  });

  @override
  State<ToolListingScreen> createState() => _ToolListingScreenState();
}

class _ToolListingScreenState extends State<ToolListingScreen> {
  static const List<String> _categories = [
    'All',
    'Power Tools',
    'Hand Tools',
    'Garden',
    'Painting',
    'Carpentry',
    'Repair',
  ];

  late TextEditingController _searchCtrl;
  late String _selectedCategory;
  bool _isGridView = true;
  bool _loading = true;
  String? _infoBanner;
  List<ToolModel> _tools = [];

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.initialQuery);
    _selectedCategory = widget.initialCategory;
    _loadTools();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadTools() async {
    setState(() {
      _loading = true;
      _infoBanner = null;
    });

    try {
      final fetched = await ToolService.fetchTools(
        search: _searchCtrl.text,
        category: _selectedCategory,
      );
      if (!mounted) return;
      setState(() {
        _tools = fetched;
        _loading = false;
      });
    } catch (e) {
      final fallback = ToolService.filterFallbackTools(
        search: _searchCtrl.text,
        category: _selectedCategory,
      );
      if (!mounted) return;
      setState(() {
        _tools = fallback;
        _loading = false;
        _infoBanner = 'Showing local catalog (connect backend API for live MongoDB tools).';
      });
    }
  }

  void _openDetails(ToolModel tool) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ToolDetailsScreen(tool: tool)),
    ).then((_) => _loadTools());
  }

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                child: GearSearchBar(
                  controller: _searchCtrl,
                  onChanged: (_) => _loadTools(),
                  onSubmitted: (_) => _loadTools(),
                  onFilterTap: () =>
                      setState(() => _isGridView = !_isGridView),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, index) {
                    final cat = _categories[index];
                    final selected = cat == _selectedCategory;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      selectedColor: AppTheme.primary,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppTheme.textDark,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedCategory = cat);
                        _loadTools();
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_tools.length} tool${_tools.length == 1 ? '' : 's'} found',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Grid View',
                          icon: Icon(
                            Icons.grid_view_rounded,
                            color: _isGridView
                                ? AppTheme.primary
                                : AppTheme.textGrey,
                          ),
                          onPressed: () => setState(() => _isGridView = true),
                        ),
                        IconButton(
                          tooltip: 'List View',
                          icon: Icon(
                            Icons.view_list_rounded,
                            color: !_isGridView
                                ? AppTheme.primary
                                : AppTheme.textGrey,
                          ),
                          onPressed: () => setState(() => _isGridView = false),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_infoBanner != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _infoBanner!,
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF8D6E00)),
                    ),
                  ),
                ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _tools.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.search_off_rounded,
                                    size: 52, color: AppTheme.textGrey),
                                const SizedBox(height: 10),
                                const Text('No tools match your search'),
                                TextButton(
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() => _selectedCategory = 'All');
                                    _loadTools();
                                  },
                                  child: const Text('Reset Filters'),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadTools,
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                if (!_isGridView) {
                                  return ListView.separated(
                                    padding: const EdgeInsets.fromLTRB(
                                        20, 6, 20, 24),
                                    itemCount: _tools.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 12),
                                    itemBuilder: (_, i) => DashboardToolCard(
                                      tool: _tools[i],
                                      isListTile: true,
                                      onViewDetails: () =>
                                          _openDetails(_tools[i]),
                                    ),
                                  );
                                }

                                final crossAxisCount =
                                    constraints.maxWidth >= 780
                                        ? 3
                                        : (constraints.maxWidth >= 420 ? 2 : 1);

                                return GridView.builder(
                                  padding:
                                      const EdgeInsets.fromLTRB(20, 6, 20, 24),
                                  itemCount: _tools.length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                    mainAxisExtent: 265,
                                  ),
                                  itemBuilder: (_, i) => DashboardToolCard(
                                    tool: _tools[i],
                                    onViewDetails: () =>
                                        _openDetails(_tools[i]),
                                  ),
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );

    if (widget.embedded) return content;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      appBar: AppBar(
        title: const Text(
          'Available Tools',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: content,
    );
  }
}
