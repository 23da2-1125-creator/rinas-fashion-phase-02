import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../data/demo_data.dart';
import '../models/product_model.dart';
import '../widgets/product_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _search = TextEditingController();
  List<ProductModel> _results =
      DemoData.products.map(ProductModel.fromLegacyProduct).toList();

  void _filter(String text) {
    setState(() {
      _results = DemoData.products
          .where((p) =>
              p.name.toLowerCase().contains(text.toLowerCase()) ||
              p.category.toLowerCase().contains(text.toLowerCase()))
          .map(ProductModel.fromLegacyProduct)
          .toList();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(18),
          child: TextField(
            controller: _search,
            autofocus: true,
            onChanged: _filter,
            decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _search.clear();
                      _filter('');
                    })),
          ),
        ),
        if (_search.text.isEmpty)
          const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),
              child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Popular: Dress, Shoes, Watch, Kids, Perfume',
                      style: TextStyle(color: AppTheme.muted)))),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(18),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: .68,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12),
            itemCount: _results.length,
            itemBuilder: (_, i) => ProductCard(product: _results[i]),
          ),
        ),
      ]),
    );
  }
}
