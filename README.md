# AI Clinic Receptionist

## Phase 1 (done)
Database schema, double-booking constraint, slot calculator and tests.

## Run
1. Install Node 22.6+ and run `npm test`.
2. Create an empty PostgreSQL database and run `psql "$DATABASE_URL" -f db/schema.sql`.

## Deployment plan
One host running three services: web app, always-on worker, managed PostgreSQL
(for example Railway or Render). Secrets go in the host's environment settings.

## Next
Phase 2: Google Calendar OAuth and two-step booking.
