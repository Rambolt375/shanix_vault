import 'package:flutter/material.dart';
import 'package:shanix_vault/pages/home.dart';
import 'package:shanix_vault/pages/analytic.dart';
import 'package:shanix_vault/pages/wishlist.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  State<MyApp> createState() => _MyApp();
}

class _MyApp extends State<MyApp> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [Home(), Analytic(), Wishlist()];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shanix Vault',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: .fromSeed(
          seedColor: Colors.black,
          primary: Colors.yellow,
          secondary: Colors.deepPurpleAccent,
        ),
      ),
      home: Scaffold(
        body: _pages[_selectedIndex],
        bottomNavigationBar: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const TextStyle(
                  color: Colors.deepPurpleAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                );
              }
              return const TextStyle(
                color: Colors.deepPurpleAccent,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              );
            }),
          ),
          child: NavigationBar(
            backgroundColor: Colors.yellow,
            indicatorColor: Colors.deepPurpleAccent,
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            destinations: [
              NavigationDestination(
                icon: Icon(
                  Icons.dashboard_outlined,
                  color: Colors.deepPurpleAccent,
                ),
                selectedIcon: Icon(Icons.dashboard, color: Colors.yellow),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.analytics_outlined,
                  color: Colors.deepPurpleAccent,
                ),
                selectedIcon: Icon(Icons.analytics, color: Colors.yellow),
                label: 'Analytics',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.favorite_border,
                  color: Colors.deepPurpleAccent,
                ),
                selectedIcon: Icon(Icons.favorite, color: Colors.yellow),
                label: 'Wishlist',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
