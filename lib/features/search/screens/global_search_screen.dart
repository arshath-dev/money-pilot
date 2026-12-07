import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../../../core/theme/app_colors_extension.dart';
import '../providers/global_search_provider.dart';
import '../models/search_result_model.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';

class GlobalSearchScreen extends ConsumerStatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  ConsumerState<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends ConsumerState<GlobalSearchScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _debounce;

  final List<String> _filters = [
    'All',
    'Transactions',
    'People Money',
    'Pending',
    'Subscriptions',
    'Clients',
    'Projects',
    'Travel',
    'Bills',
    'Accounts',
    'Goals',
    'Investments',
    'Categories'
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchController.text = ref.read(searchQueryProvider);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      ref.read(searchQueryProvider.notifier).state = value;
    });
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(searchQueryProvider.notifier).state = '';
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final query = ref.watch(searchQueryProvider);
    final searchResultsAsync = ref.watch(globalSearchProvider);
    final currentFilter = ref.watch(searchFilterProvider);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Premium Search Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(FluentIcons.arrow_left_24_regular, color: colors.textPrimary),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => context.pop(),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Search MoneyPilot',
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Find transactions, people, pending money, subscriptions, clients, and more.',
                    style: TextStyle(color: colors.textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  
                  // 2. Large search input
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      focusNode: _focusNode,
                      onChanged: _onSearchChanged,
                      autofocus: true,
                      style: TextStyle(color: colors.textPrimary, fontSize: 16),
                      decoration: InputDecoration(
                        hintText: 'Search Rahul, Netflix, Food, RDS, Travel...',
                        hintStyle: TextStyle(color: colors.textSecondary.withValues(alpha: 0.7), fontSize: 15),
                        prefixIcon: Icon(FluentIcons.search_24_regular, color: colors.primary),
                        suffixIcon: query.isNotEmpty
                            ? IconButton(
                                icon: Icon(FluentIcons.dismiss_circle_24_filled, color: colors.textSecondary),
                                onPressed: _clearSearch,
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // 3. Filter Chips
            SizedBox(
              height: 50,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final filter = _filters[index];
                  final isSelected = currentFilter == filter;
                  return FilterChip(
                    label: Text(filter),
                    selected: isSelected,
                    showCheckmark: false,
                    onSelected: (selected) {
                      ref.read(searchFilterProvider.notifier).state = filter;
                    },
                    backgroundColor: colors.surface,
                    selectedColor: colors.primary.withValues(alpha: 0.15),
                    labelStyle: TextStyle(
                      color: isSelected ? colors.primary : colors.textSecondary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? colors.primary : colors.border,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            // 4. Results Area
            Expanded(
              child: query.isEmpty
                  ? _buildEmptyState(colors)
                  : searchResultsAsync.when(
                      skipLoadingOnReload: true,
                      loading: () => _buildLoadingState(colors),
                      error: (err, _) => _buildErrorState(colors, err.toString()),
                      data: (results) {
                        if (results.isEmpty) {
                          return _buildNoResultsState(colors, query);
                        }
                        
                        // Group results
                        final Map<String, List<SearchResult>> grouped = {};
                        for (var r in results) {
                          grouped.putIfAbsent(r.group, () => []).add(r);
                        }

                        return CustomScrollView(
                          slivers: [
                            SliverPadding(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              sliver: SliverToBoxAdapter(
                                child: Text(
                                  'Found ${results.length} result${results.length == 1 ? '' : 's'}',
                                  style: TextStyle(color: colors.textSecondary, fontSize: 13),
                                ),
                              ),
                            ),
                            SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final group = grouped.keys.elementAt(index);
                                  final groupResults = grouped[group]!;

                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                                        child: Text(
                                          group.toUpperCase(),
                                          style: TextStyle(
                                            color: colors.textSecondary, 
                                            fontSize: 12, 
                                            fontWeight: FontWeight.bold, 
                                            letterSpacing: 1.2
                                          ),
                                        ),
                                      ),
                                      ListView.separated(
                                        padding: const EdgeInsets.symmetric(horizontal: 16),
                                        shrinkWrap: true,
                                        physics: const NeverScrollableScrollPhysics(),
                                        itemCount: groupResults.length,
                                        separatorBuilder: (context, _) => const SizedBox(height: 8),
                                        itemBuilder: (context, idx) => _buildResultCard(context, groupResults[idx], colors),
                                      ),
                                    ],
                                  );
                                },
                                childCount: grouped.keys.length,
                              ),
                            ),
                            const SliverToBoxAdapter(child: SizedBox(height: 32)),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(BuildContext context, SearchResult r, AppColorsExtension colors) {
    String dateStr = '';
    if (r.date != null) {
      dateStr = ' • ${DateFormatter.formatTransactionDate(r.date!)}';
    }

    return Card(
      margin: EdgeInsets.zero,
      color: colors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          _focusNode.unfocus();
          context.push(r.route);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: (r.color ?? colors.primary).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(r.icon, color: r.color ?? colors.primary, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.title,
                      style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      r.subtitle ?? 'No details',
                      style: TextStyle(color: colors.textSecondary, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (r.group != 'Transactions' && r.group != 'Pending Money') ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: colors.border,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          r.group,
                          style: TextStyle(color: colors.textSecondary, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ]
                  ],
                ),
              ),
              if (r.amount != null) ...[
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      CurrencyFormatter.format(r.amount!),
                      style: TextStyle(
                        color: r.color ?? colors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    if (dateStr.isNotEmpty)
                      Text(
                        dateStr.replaceAll(' • ', ''),
                        style: TextStyle(color: colors.textSecondary, fontSize: 12),
                      ),
                  ],
                ),
              ] else ...[
                Icon(FluentIcons.chevron_right_24_regular, color: colors.textSecondary, size: 20),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppColorsExtension colors) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(FluentIcons.search_info_24_regular, size: 64, color: colors.primary),
          ),
          const SizedBox(height: 24),
          Text(
            'Search anything in MoneyPilot',
            style: TextStyle(color: colors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Try searching for:\nRahul, Netflix, Food, RDS, Travel',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.textSecondary, fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState(AppColorsExtension colors, String query) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colors.expense.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(FluentIcons.search_square_24_regular, size: 64, color: colors.expense),
          ),
          const SizedBox(height: 24),
          Text(
            'No results found',
            style: TextStyle(color: colors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Try a different keyword or check spelling.',
            style: TextStyle(color: colors.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(AppColorsExtension colors) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: colors.primary),
          const SizedBox(height: 24),
          Text(
            'Searching MoneyPilot...',
            style: TextStyle(color: colors.textSecondary, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(AppColorsExtension colors, String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(FluentIcons.error_circle_24_regular, size: 64, color: colors.expense),
          const SizedBox(height: 16),
          Text(
            'Search could not be loaded',
            style: TextStyle(color: colors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () {
              final query = ref.read(searchQueryProvider);
              ref.read(searchQueryProvider.notifier).state = '';
              Future.microtask(() => ref.read(searchQueryProvider.notifier).state = query);
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

