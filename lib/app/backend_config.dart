// Where the app downloads the shared academic calendar from (Supabase).
//
// Both values are baked in at build time with
//   flutter run --dart-define-from-file=config/backend.json
// (copy config/backend.example.json to config/backend.json and fill it in).
// The anon key is public by design: it can only READ, because Row Level
// Security on the table allows nothing else. It is still not committed.
// If either value is empty the feature is off and the app makes no
// network calls.
const supabaseUrl = String.fromEnvironment('BACKBENCH_SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('BACKBENCH_SUPABASE_ANON_KEY');

bool get backendConfigured =>
    supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
