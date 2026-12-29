import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orbit_ai/config/app_theme.dart';
import 'package:orbit_ai/features/home/views/home_page.dart';

void main() => runApp(const ProviderScope(child: OrbitApp()));

class OrbitApp extends StatelessWidget {
  const OrbitApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Orbit AI',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    home: const HomePage(),
  );
}
