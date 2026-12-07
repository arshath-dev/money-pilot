import 'package:flutter/material.dart';
import '../../../core/widgets/app_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import 'package:finance_manager/core/utils/icon_mapper.dart';
import '../providers/categories_provider.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text('Categories', style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary)),
        backgroundColor: colors.surface,
        iconTheme: IconThemeData(color: colors.textPrimary),
        actions: [
          IconButton(
            icon: Icon(FluentIcons.add_24_regular, color: colors.primary),
            onPressed: () => context.push('/categories/add'),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: colors.primary,
          unselectedLabelColor: colors.textSecondary,
          indicatorColor: colors.primary,
          tabs: [
            Tab(
              text: categoriesAsync.maybeWhen(
                skipLoadingOnReload: true,
                data: (cats) => 'Expense (${cats.where((c) => c.type.toLowerCase() == 'expense').length})',
                orElse: () => 'Expense',
              ),
            ),
            Tab(
              text: categoriesAsync.maybeWhen(
                skipLoadingOnReload: true,
                data: (cats) => 'Income (${cats.where((c) => c.type.toLowerCase() == 'income').length})',
                orElse: () => 'Income',
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search categories...',
                prefixIcon: Icon(FluentIcons.search_24_regular, color: colors.textSecondary),
                filled: true,
                fillColor: colors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              style: TextStyle(color: colors.textPrimary),
            ),
          ),
          Expanded(
            child: categoriesAsync.when(
              skipLoadingOnReload: true,
              data: (categories) {
                // Filter by search query (case-insensitive substring)
                final filtered = categories.where((c) {
                  final nameMatch = c.name.toLowerCase().contains(_searchQuery);
                  // Include note or type match if desired
                  return nameMatch;
                }).toList();

                final expenseCats = filtered.where((c) => c.type.toLowerCase() == 'expense').toList();
                final incomeCats = filtered.where((c) => c.type.toLowerCase() == 'income').toList();

                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildCategoryList(expenseCats, colors),
                    _buildCategoryList(incomeCats, colors),
                  ],
                );
              },
              loading: () => const SkeletonList(rows: 3),
              error: (err, _) => Center(child: Text('Error loading categories', style: TextStyle(color: colors.expense))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList(List categories, AppColorsExtension colors) {
    if (categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(FluentIcons.box_search_24_regular, size: 48, color: colors.textSecondary.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text('No categories found', style: TextStyle(color: colors.textSecondary)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: categories.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final cat = categories[index];
        final catColor = Color(cat.color);
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            // Edit category when tapped
            context.push('/categories/edit/${cat.id}');
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: catColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(IconMapper.getIcon(cat.icon), color: catColor),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(cat.name, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(
                        cat.type.toUpperCase(),
                        style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.1),
                      ),
                    ],
                  ),
                ),
                Icon(FluentIcons.chevron_right_24_regular, color: colors.textSecondary, size: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}
