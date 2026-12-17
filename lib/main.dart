import 'package:flutter_run_tracker_app/views/splash_screen_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
 
void main() async {
  //-----------ตั้งค่าการใฃ้งาน Supabase----------------
  WidgetsFlutterBinding.ensureInitialized();
 
  await Supabase.initialize(
    url: 'https://vqnoqdielmvonxihhcsv.supabase.co',
    publishableKey: 'sb_publishable_sFLbUGb2hvZAF-TEc_dWEQ_cWor1uSZ',
  );
 
  runApp(
    FlutterRunTrackerApp()
  );
}
 
class FlutterRunTrackerApp extends StatefulWidget {
  const FlutterRunTrackerApp({super.key});
 
  @override
  State<FlutterRunTrackerApp> createState() => _FlutterRunTrackerAppState();
}
 
class _FlutterRunTrackerAppState extends State<FlutterRunTrackerApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const SplashScreenUi(),
      theme: ThemeData(
        textTheme: GoogleFonts.kanitTextTheme(
          Theme.of(context).textTheme,
        ),
      ),
    );
  }
}
 
 