import 'package:flutter/material.dart';
import 'trending_movies_page.dart';
import 'trending_tv_page.dart';
import 'search_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const TrendingMoviesPage(),
      const TrendingTvPage(),
      const SearchPage(),
      const ProfilePage(),
    ];

    final labels = ['Movies', 'TV', 'Search', 'Profile'];
    final icons = [Icons.movie, Icons.tv, Icons.search, Icons.person];

    return Scaffold(
      appBar: AppBar(title: Text(labels[_index])),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (var i = 0; i < labels.length; i++)
            NavigationDestination(icon: Icon(icons[i]), label: labels[i]),
        ],
      ),
    );
  }
}
