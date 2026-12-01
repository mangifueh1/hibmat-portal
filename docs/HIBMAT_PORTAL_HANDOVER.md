# HIBMAT Portal Handover

## 1. Project Overview

HIBMAT Portal is a university academic results management MVP. It provides role-specific student, teacher and administrator experiences. The implemented workflow is:

1. An administrator creates academic structure.
2. An approved teacher selects a faculty and department, enters a course, and selects an academic year and semester.
3. The teacher chooses an `.xlsx` workbook and validates it locally.
4. The teacher confirms publication.
5. Supabase RPC inserts the batch atomically and makes it visible to the student.
6. A student registers with a matricule and can see only published results associated with that student.

## 2. Technology Stack

- Flutter and Dart
- Supabase Auth and PostgreSQL
- Riverpod for state and dependency management
- GoRouter for route and role guarding
- `file_picker` and `excel` for workbook selection and parsing
- Material 3 with a reusable light theme

## 3. Application Architecture

The project follows feature-first organization:

- `lib/core/`: Supabase configuration, routing and theme.
- `lib/features/authentication/`: login, registration and password reset.
- `lib/features/student/`: student screens and Supabase result access.
- `lib/features/teacher/`: upload workflow, Excel validation and history.
- `lib/features/administrator/`: dashboards, academic CRUD and read-only directories.
- `lib/shared/`: auth state, reusable repository, navigation shell and UI widgets.

Each feature separates presentation, data access and domain behavior where practical. Flutter widgets do not contain database joins or raw administrative writes outside repositories.

## 4. Supabase Configuration

The Supabase URL and publishable key are compile-time values in `lib/core/config/supabase_config.dart`, with `.env.example` documenting variable names:

```text
SUPABASE_URL=https://clmrjiqxbjgqrbomonud.supabase.co
SUPABASE_PUBLISHABLE_KEY=sb_publishable_-VbBuVDGaBu44v0JV-3HPw_nuh-ZVqO
```

Run with values, for example:

```text
flutter run --dart-define=SUPABASE_URL=https://... --dart-define=SUPABASE_PUBLISHABLE_KEY=...
```

The publishable key is intentionally client-safe. No service-role key is included.

## 5. Database Schema

The migration is [202611300001_initial_hibmat_schema.sql](../supabase/migrations/202611300001_initial_hibmat_schema.sql).

- `profiles`: authenticated user information. Columns include `id`, `full_name`, `email`, `matricule`, `role`, `teacher_approved`, `faculty_id`, `department_id`, `created_at`, `updated_at`.
- `faculties`: `id`, `name`, `code`, `description`, `created_at`, `updated_at`.
- `departments`: `id`, `faculty_id`, `name`, `code`, `description`, `created_at`, `updated_at`.
- `courses`: `id`, `department_id`, `course_code`, `course_title`, `credit_value`, `created_at`, `updated_at`.
- `academic_years`: `id`, `name`, `is_current`, `created_at`.
- `semesters`: `id`, `name`, `created_at`.
- `result_uploads`: `id`, `teacher_id`, `course_id`, `faculty_id`, `department_id`, `academic_year_id`, `semester_id`, `file_name`, `total_records`, `valid_records`, `invalid_records`, `status`, `published_at`, `created_at`.
- `student_results`: `id`, `student_id`, `matricule`, `course_id`, `result_upload_id`, `academic_year_id`, `semester_id`, `examination_type`, `score`, `grade`, `result_status`, `created_at`.
- `result_upload_errors`: `id`, `upload_id`, `row_number`, `matricule`, `error_message`, `created_at`.

Deletion uses restricted foreign keys for academic records and cascading deletion for upload errors. The regular-result unique index prevents duplicate regular results for a student/course/year/semester. `examination_type` allows future resit support.

## 6. Database Relationships

```mermaid
erDiagram
  PROFILES ||--o{ STUDENT_RESULTS : has
  FACULTIES ||--o{ DEPARTMENTS : contains
  DEPARTMENTS ||--o{ COURSES : offers
  PROFILES ||--o{ RESULT_UPLOADS : uploads
  RESULT_UPLOADS ||--o{ STUDENT_RESULTS : publishes
  COURSES ||--o{ RESULT_UPLOADS : classified_by
  ACADEMIC_YEARS ||--o{ STUDENT_RESULTS : contains
  SEMESTERS ||--o{ STUDENT_RESULTS : contains
```

## 7. Row Level Security

RLS is enabled on every application table.

- Students can read results matching their profile ID. Result rows are created only by the atomic publish RPC, which marks the upload as published in the same transaction.
- Student profile updates preserve existing role and matricule.
- Public registration creates student profiles by default. Teacher registration creates an unapproved teacher profile; only an administrator can approve it.
- Approved teachers can create their own upload records and enter courses for their department. Pending teachers are blocked from teacher routes and upload operations.
- Administrators can read and manage faculties, departments, courses and academic calendars. They can inspect profiles and all uploads/results.
- Direct result inserts are blocked for normal client roles; publication goes through a secure RPC.

## 8. Authentication and Authorization

Email/password login is implemented through Supabase Auth. Student and teacher registration are separate; an administrator must approve a new teacher before teacher tools become available. Forgot-password calls Supabase reset email. GoRouter redirects users to role-specific routes. Logout signs out and invalidates auth state.

Teachers can request an account from the login screen. Administrators approve requests from the Teacher Directory. Existing teacher profiles are marked approved by the teacher-approval migration.

Administrators are provisioned manually:

```sql
update public.profiles
set role = 'administrator'
where email = 'admin@example.com';
```

## 9. Student Portal

- Dashboard: profile name, matricule, faculty, department and available published results.
- My Results: year and semester selectors, course, score, grade, credits and pass/fail status.
- My Profile: read-only academic identity, password change and logout.

## 10. Teacher Portal

- Dashboard: upload totals and recent upload activity.
- Upload workflow: dependent faculty/department selectors, a teacher-entered course in `CODE - Course title` format, and year/semester selectors.
- Workbook upload: `.xlsx` only using `file_picker`.
- Preview and validation: required headers, missing/duplicate matricules, numeric score checks and 0–100 range checks.
- Publication: confirmation summary followed by the `publish_result_batch` RPC.
- History: the teacher's upload records and status.

## 11. Administrator Portal

- Dashboard: live counts and recent activity.
- Academic management: add/delete faculties and departments.
- Course management: search, add and delete courses.
- Student directory: read-only. Teacher directory: review and approve new teacher requests.
- Results management: inspect all uploads.

## 12. Excel Template

The workbook must use a header row. Supported required header names:

- `Matricule` (required)
- `Student Name` or `Name` (optional)
- `Score` (required)

Example:

```csv
Matricule,Student Name,Score
STU-001,Example Student,75
STU-002,Example Student Two,48
```

The example is in [excel_template.csv](excel_template.csv). Scores must be numeric and in the range 0–100. Duplicate and unknown matricules are rejected by validation/publishing. The RPC rejects duplicates already stored.

## 13. Result Publication Workflow

The teacher creates a draft upload, locally validates rows, then confirms publication. The RPC verifies teacher role, upload ownership and every academic ID. It verifies each student matricule, score and existing duplicate result. It inserts all rows and marks the upload published in one PostgreSQL transaction. If any exception occurs, PostgreSQL rolls back every insert and status change.

## 14. Application Navigation

- `/login`: all signed-out users.
- `/register`: public student registration.
- `/teacher/register`: teacher account request.
- `/teacher/pending-approval`: waiting room for unapproved teachers.
- `/forgot-password`: password reset.
- `/student/*`: students only.
- `/teacher/*`: teachers only.
- `/admin/*`: administrators only.

Server-side RLS remains the final security boundary for every route.

## 15. Installation and Setup

```text
flutter pub get
flutter analyze
flutter test
flutter run
```

Apply [the migration](../supabase/migrations/202611300001_initial_hibmat_schema.sql) using Supabase SQL editor or Supabase CLI. Optionally run [demo_seed.sql](../supabase/seed/demo_seed.sql).

## 16. Demo Setup

1. Apply every database migration in filename order.
2. In Supabase Auth, create an administrator and assign the administrator role manually.
3. Register a teacher account and approve it from the Teacher Directory.
4. Sign in as administrator and add faculties and departments.
5. Sign in as the approved teacher, select academic information, enter the course, and upload an Excel workbook.
6. Validate and publish the batch.
7. Register as a student using the same matricule present in the workbook.
8. Sign in as that student and open My Results.

## 17. Environment Variables

Only `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` are required in the Flutter client. Never place a service-role or secret key in this application.

## 18. Known Limitations

- Existing SQL migrations must be executed manually in Supabase.
- Administrator and teacher accounts require manual provisioning.
- Email confirmation and redirect URLs must be configured in Supabase Auth.
- Storage for original Excel files is not implemented; only file metadata is stored.
- Edit operations for academic records and published results are not included.
- Server-side Excel file content is not stored or reprocessed.

## 19. Future Improvements

- PDF/printable transcripts
- Resit examination support
- Email and in-app notifications
- Advanced reports and export
- Private Storage bucket for original workbooks
- Academic-year and semester management UI

## 20. Development Continuation Guide

Add stateful features under `lib/features/<feature>/presentation`, remote operations under `lib/features/<feature>/data`, and reusable UI under `lib/shared/widgets`. Add migrations under `supabase/migrations` and never use a service-role key in the Flutter app.
