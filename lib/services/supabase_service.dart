import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static const String supabaseUrl = 'https://itmkmwkbzemetnoccimy.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Iml0bWttd2tiemVtZXRub2NjaW15Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc4NTY3MjksImV4cCI6MjA4MzQzMjcyOX0.TaaGtsbpgAxYDGmcLjMsi0hQFMz-XJahMA0p_pSDGSI';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
