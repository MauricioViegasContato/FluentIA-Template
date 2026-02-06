import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/conversation_provider.dart';
import 'screens/login_screen.dart';
import 'services/gamification_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GamificationService()),
        ChangeNotifierProxyProvider<GamificationService, ConversationProvider>(
          create: (_) => ConversationProvider(),
          update: (_, game, provider) => provider!..update(game),
        ),
      ],
      child: MaterialApp(
        title: 'FluentIA',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          textTheme: GoogleFonts.outfitTextTheme(),
          useMaterial3: true,
        ),
        home: const LoginScreen(),
      ),
    );
  }
}
