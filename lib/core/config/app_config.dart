const gymName = String.fromEnvironment(
  'GYM_NAME',
  defaultValue: 'Jiu Jitsu Lab',
);

const url = String.fromEnvironment('SUPABASE_URL');

const anon = String.fromEnvironment('SUPABASE_ANON_KEY');

const redirect = String.fromEnvironment(
  'AUTH_REDIRECT',
  defaultValue: 'com.mmagym.app://login-callback',
);
