import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/favorites_service.dart';
import 'detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: Consumer<FavoritesService>(
        builder: (context, favSvc, _) {
          final items = favSvc.favorites;
          if (items.isEmpty) {
            return const Center(child: Text('No favorites yet'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, idx) {
              final item = items[idx];
              return Dismissible(
                key: Key('${item.head}-${item.tail}'),
                direction: DismissDirection.horizontal,
                onDismissed: (_) {
                  favSvc.remove(item);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${item.name} removed from favorites')));
                },
                background: Container(color: Colors.red, alignment: Alignment.centerLeft, padding: const EdgeInsets.only(left: 20), child: const Icon(Icons.delete, color: Colors.white)),
                secondaryBackground: Container(color: Colors.red, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), child: const Icon(Icons.delete, color: Colors.white)),
                child: ListTile(
                  leading: Image.network(item.image, width: 56, height: 56, fit: BoxFit.cover),
                  title: Text(item.name),
                  subtitle: Text(item.gameSeries),
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(amiibo: item)));
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
