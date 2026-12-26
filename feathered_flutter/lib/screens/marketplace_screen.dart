import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../state/app_controller.dart';
import '../widgets/empty_state.dart';

class MarketplaceScreen extends StatefulWidget {
  final AppController controller;

  const MarketplaceScreen({super.key, required this.controller});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  String _selectedCategory = 'All';
  String _query = '';
  static const _categories = ['All', 'Electronics', 'Fashion', 'Vehicles', 'Home', 'Services', 'Phones'];

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final items = widget.controller.products.where((p) {
      final matchesCat = _selectedCategory == 'All' || p.category.toLowerCase() == _selectedCategory.toLowerCase();
      final matchesQuery = _query.isEmpty || p.title.toLowerCase().contains(_query.toLowerCase());
      return matchesCat && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: c.bgScreen,
      appBar: AppBar(
        title: const Text('MarketPoint', style: TextStyle(fontWeight: FontWeight.w700)),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: widget.controller.navigateBack),
      ),
      body: RefreshIndicator(
        onRefresh: () => widget.controller.refreshProducts(category: _selectedCategory),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Search MarketPoint...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final cat = _categories[i];
                    final active = cat == _selectedCategory;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: active,
                      onSelected: (_) {
                        setState(() => _selectedCategory = cat);
                        widget.controller.refreshProducts(category: cat);
                      },
                    );
                  },
                ),
              ),
            ),
            if (widget.controller.isMarketplaceLoading && items.isEmpty)
              const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
            else if (items.isEmpty)
              const SliverFillRemaining(
                child: EmptyStateWidget(
                  icon: Icons.storefront_outlined,
                  title: 'No listings found',
                  subtitle: 'Try another category or pull down to refresh.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.78,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      final p = items[i];
                      return Container(
                        decoration: BoxDecoration(
                          color: c.bgCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: c.border),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: p.imageUrl.isNotEmpty
                                  ? CachedNetworkImage(imageUrl: p.imageUrl, width: double.infinity, fit: BoxFit.cover)
                                  : Container(color: c.bgChip, child: Icon(Icons.inventory_2_outlined, size: 38, color: c.textMuted)),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${p.currency} ${p.effectivePrice.toStringAsFixed(0)}',
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.primaryBlue),
                                  ),
                                  Text(
                                    p.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: c.textPrimary),
                                  ),
                                  if (p.location.isNotEmpty)
                                    Text(
                                      p.location,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 11.5, color: c.textMuted),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    childCount: items.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
