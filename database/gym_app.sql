-- Gym app: tables, PK/FK and a transaction
PRAGMA foreign_keys = ON;  -- SQLite only: turns on FK checks

-- 1. Tables
CREATE TABLE users (
  user_id    INTEGER PRIMARY KEY,
  name       VARCHAR(100) NOT NULL,
  email      VARCHAR(100) UNIQUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE workouts (
  workout_id   INTEGER PRIMARY KEY,
  user_id      INTEGER NOT NULL,
  workout_date DATE,
  duration_min INTEGER,
  FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE exercises (
  exercise_id   INTEGER PRIMARY KEY,
  workout_id    INTEGER NOT NULL,
  exercise_name VARCHAR(100),
  sets          INTEGER,
  reps          INTEGER,
  weight_kg     DECIMAL(5,1),
  FOREIGN KEY (workout_id) REFERENCES workouts(workout_id)
);

-- 2. Transaction: save a user, a workout and its exercises together
BEGIN;
INSERT INTO users (user_id, name, email) VALUES (1, 'Aktilek', 'aktilek@example.com');
INSERT INTO workouts (workout_id, user_id, workout_date, duration_min) VALUES (1, 1, '2026-12-10', 60);
INSERT INTO exercises (exercise_id, workout_id, exercise_name, sets, reps, weight_kg) VALUES
  (1, 1, 'Bench press', 3, 10, 60),
  (2, 1, 'Squat', 3, 8, 80);
COMMIT;

-- 3. ROLLBACK test: this workout is cancelled, so it must not be saved
BEGIN;
INSERT INTO workouts (workout_id, user_id, workout_date, duration_min) VALUES (2, 1, '2026-12-11', 45);
ROLLBACK;

-- 4. Check the result
SELECT u.name, w.workout_date, e.exercise_name, e.sets, e.reps, e.weight_kg
FROM users u
JOIN workouts w ON w.user_id = u.user_id
JOIN exercises e ON e.workout_id = w.workout_id;

SELECT COUNT(*) AS workouts_saved FROM workouts;
