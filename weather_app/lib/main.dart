import 'package:flutter/material.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.lightBlue),
        useMaterial3: true,
      ),
      home: const WeatherHomePage(),
    );
  }
}

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  static const List<WeatherTab> tabs = [
    WeatherTab(
      label: 'Currently',
      icon: Icons.wb_sunny_outlined,
    ),
    WeatherTab(
      label: 'Today',
      icon: Icons.today_outlined,
    ),
    WeatherTab(
      label: 'Weekly',
      icon: Icons.calendar_month_outlined,
    ),
  ];

  final PageController _pageController = PageController();
  final TextEditingController _searchController = TextEditingController();
  int _selectedIndex = 0;
  String _locationText = '';

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchPressed() {
    FocusScope.of(context).unfocus();

    setState(() {
      _locationText = _searchController.text.trim();
    });
  }

  void _onGeolocationPressed() {
    FocusScope.of(context).unfocus();
    _searchController.clear();

    setState(() {
      _locationText = 'Geolocation';
    });
  }

  void _onTabSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });

    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: ResponsiveSearchBar(
          controller: _searchController,
          onSearchPressed: _onSearchPressed,
          onGeolocationPressed: _onGeolocationPressed,
        ),
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        children: [
          for (final tab in tabs)
            TabContent(
              title: tab.label,
              locationText: _locationText,
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onTabSelected,
          items: [
            for (final tab in tabs)
              BottomNavigationBarItem(
                icon: Icon(tab.icon),
                label: tab.label,
              ),
          ],
        ),
      ),
    );
  }
}

class ResponsiveSearchBar extends StatelessWidget {
  const ResponsiveSearchBar({
    required this.controller,
    required this.onSearchPressed,
    required this.onGeolocationPressed,
    super.key,
  });

  final TextEditingController controller;
  final VoidCallback onSearchPressed;
  final VoidCallback onGeolocationPressed;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, _) {
        return Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: 'Search location',
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.secondaryContainer,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => onSearchPressed(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: 'Search',
              onPressed: onSearchPressed,
              icon: const Icon(Icons.search),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: 'Use current location',
              onPressed: onGeolocationPressed,
              icon: const Icon(Icons.my_location),
            ),
          ],
        );
      },
    );
  }
}

class TabContent extends StatelessWidget {
  const TabContent({
    required this.title,
    required this.locationText,
    super.key,
  });

  final String title;
  final String locationText;

  @override
  Widget build(BuildContext context) {
    final displayText = locationText.isEmpty ? title : '$title\n$locationText';

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              displayText,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displayMedium,
            ),
          ),
        ),
      ),
    );
  }
}

class WeatherTab {
  const WeatherTab({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;
}
