import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/amiibo.dart';
import '../services/favorites_service.dart';

class DetailScreen extends StatelessWidget {
  final Amiibo amiibo;
  const DetailScreen({super.key, required this.amiibo});

  @override
  Widget build(BuildContext context) {
    final favSvc = Provider.of<FavoritesService>(context);
    final isFav = favSvc.isFavorite(amiibo);

    return Scaffold(
      appBar: AppBar(
        title: Text(amiibo.name),
        actions: [
          IconButton(
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.red : null),
            onPressed: () {
              if (isFav) {
                favSvc.remove(amiibo);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Removed from favorites')));
              } else {
                favSvc.add(amiibo);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to favorites')));
              }
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Image.network(amiibo.image, height: 220, fit: BoxFit.contain)),
            const SizedBox(height: 12),
            Text(amiibo.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text('Character: ${amiibo.character}'),
            Text('Amiibo Series: ${amiibo.amiiboSeries}'),
            Text('Game Series: ${amiibo.gameSeries}'),
            Text('Type: ${amiibo.type}'),
            const SizedBox(height: 12),
            const Text('Release:', style: TextStyle(fontWeight: FontWeight.bold)),
            ..._buildReleaseWidgets(amiibo.release),
            const SizedBox(height: 16),
            Text('Head: ${amiibo.head}'),
            Text('Tail: ${amiibo.tail}'),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildReleaseWidgets(Map<String, dynamic> release) {
    final widgets = <Widget>[];
    if (release.isEmpty) {
      widgets.add(const Text('-'));
    } else {
      release.forEach((k, v) {
        widgets.add(Text('$k : ${v ?? "-"}'));
      });
    }
    return widgets;
  }
}
