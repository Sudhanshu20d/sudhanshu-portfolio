import 'package:flutter/material.dart';
import 'portfolio/portfolio_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Sudhanshu Singh — Flutter Developer in Mumbai',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF101110),
      colorScheme: const ColorScheme.dark(primary: Color(0xFFD2F832)),
      useMaterial3: true,
    ),
    home: const PortfolioHomePage(),
  );
}
