// Base URL of the Cloudflare Worker API (same backend as the React app).
// Override at build/run time: --dart-define=API_URL=http://192.168.1.10:8787
const String kApiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://localhost:8787',
);
