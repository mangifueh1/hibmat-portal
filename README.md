# HIBMAT Portal

A Flutter and Supabase academic results management MVP for students, teachers and administrators.

## Setup

```text
flutter pub get
cd tool/splash_generator
dart pub get
cd ../..
dart run tool/splash_generator/bin/create.dart
flutter analyze
flutter test
flutter run
```

The splash generator is isolated from the app dependencies because its image
processing dependency conflicts with the Excel package's archive dependency.

Apply the SQL files in `supabase/migrations` in filename order in the Supabase SQL editor before running the application. Optionally run `supabase/seed/demo_seed.sql` to create demonstration academic data.

Supabase client configuration is in `.env.example` and `lib/core/config/supabase_config.dart`. Pass compile-time values with `--dart-define` if the deployment environment does not use the bundled demo defaults.

See `docs/HIBMAT_PORTAL_HANDOVER.md` for architecture, database, RLS, authentication, workflow and manual setup instructions.
