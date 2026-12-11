CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE staff (
  id serial PRIMARY KEY, email text UNIQUE NOT NULL, password_hash text NOT NULL,
  role text NOT NULL CHECK (role IN ('admin','receptionist','doctor')));

CREATE TABLE doctors (
  id serial PRIMARY KEY, name text NOT NULL, specialty text NOT NULL,
  expertise text[] NOT NULL DEFAULT '{}',
  duration_min int NOT NULL CHECK (duration_min > 0),
  buffer_min int NOT NULL DEFAULT 0 CHECK (buffer_min >= 0),
  fee_pkr int NOT NULL CHECK (fee_pkr >= 0),
  calendar_id text, refresh_token_encrypted text,
  active boolean NOT NULL DEFAULT true);

-- weekday: 0 = Sunday. Minutes are counted from local midnight.
CREATE TABLE working_hours (
  doctor_id int NOT NULL REFERENCES doctors, weekday int NOT NULL CHECK (weekday BETWEEN 0 AND 6),
  start_min int NOT NULL, end_min int NOT NULL, CHECK (start_min < end_min),
  kind text NOT NULL DEFAULT 'work' CHECK (kind IN ('work','break')));

CREATE TABLE time_off (
  doctor_id int NOT NULL REFERENCES doctors,
  starts_at timestamptz NOT NULL, ends_at timestamptz NOT NULL, CHECK (starts_at < ends_at));

CREATE TABLE patients (
  id serial PRIMARY KEY, full_name text NOT NULL, phone text NOT NULL, email text,
  registered_at timestamptz NOT NULL DEFAULT now(), UNIQUE (phone, full_name));

CREATE TABLE appointments (
  id serial PRIMARY KEY, reference text UNIQUE NOT NULL,
  patient_id int NOT NULL REFERENCES patients, doctor_id int NOT NULL REFERENCES doctors,
  concern text NOT NULL,
  starts_at timestamptz NOT NULL, ends_at timestamptz NOT NULL, blocks_until timestamptz NOT NULL,
  status text NOT NULL DEFAULT 'pending' CHECK (status IN
    ('pending','confirmed','rescheduled','cancelled','completed','no_show')),
  google_event_id text UNIQUE, cancelled_at timestamptz, cancel_reason text,
  CHECK (starts_at < ends_at AND ends_at <= blocks_until),
  CONSTRAINT no_double_booking EXCLUDE USING gist
    (doctor_id WITH =, tstzrange(starts_at, blocks_until) WITH &&)
    WHERE (status <> 'cancelled'));

CREATE TABLE reminders (
  appointment_id int NOT NULL REFERENCES appointments, appointment_start timestamptz NOT NULL,
  send_at timestamptz NOT NULL, sent_at timestamptz, attempts int NOT NULL DEFAULT 0,
  last_error text, PRIMARY KEY (appointment_id, appointment_start));

CREATE TABLE audit_log (
  id bigserial PRIMARY KEY, at timestamptz NOT NULL DEFAULT now(),
  actor text NOT NULL, action text NOT NULL, appointment_id int REFERENCES appointments);
