import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/favorites_service.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final favService = FavoritesService();
  await favService.loadFavorites();
  runApp(
    ChangeNotifierProvider<FavoritesService>.value(
      value: favService,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nitendo Amiibo App',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
