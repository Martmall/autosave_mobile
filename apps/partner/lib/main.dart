import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const ProviderScope(child: DriveHubPartnerApp()));
}

class DriveHubPartnerApp extends StatelessWidget {
  const DriveHubPartnerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DriveHub Partner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF042C53)),
        textTheme: GoogleFonts.interTextTheme(),
      ),
      home: const _PartnerHome(),
    );
  }
}

/// Placeholder screen.
///
/// The full partner app (pickup camera flow + OTP + trip tracking) lives in
/// a later milestone. For now this exists so the monorepo compiles cleanly
/// and Melos can bootstrap both apps together.
class _PartnerHome extends StatelessWidget {
  const _PartnerHome();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF042C53),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    color: const Color(0xFFBA7517),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.storefront_rounded,
                      color: Colors.white, size: 36),
                ),
                const SizedBox(height: 24),
                const Text(
                  'DriveHub Partner',
                  style: TextStyle(
                    fontSize: 28, fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Vendor app — coming soon.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xB3FFFFFF),
                  ),
                ),
                const SizedBox(height: 40),
                Text(
                  'The pickup camera flow, OTP verification, '
                  'and trip tracking screens will be built in the next milestone. '
                  'The shared package and API client are already in place.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.6),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
