import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'src/widgets/game_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://kwxxyboqsvqwyueuxjfh.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imt3eHh5Ym9xc3Zxd3l1ZXV4amZoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIxODgwMzUsImV4cCI6MjA3Nzc2NDAzNX0.sAXr95jOk4tKb8TyORHjjfigiE34_RXshqnNz_8NF6Y',
  );

  runApp(const GameApp());
}
