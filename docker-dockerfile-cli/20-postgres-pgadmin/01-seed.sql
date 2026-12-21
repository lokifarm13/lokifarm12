BEGIN;
CREATE TABLE courses (
    id integer PRIMARY KEY,
    title text NOT NULL UNIQUE
);
CREATE TABLE marks (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    course_id integer NOT NULL REFERENCES courses(id),
    points integer NOT NULL CHECK (points BETWEEN 0 AND 100)
);
INSERT INTO courses (id, title) VALUES (1, 'SQL'), (2, 'Linux');
INSERT INTO marks (course_id, points) VALUES (1, 80), (1, 100), (2, 75);
COMMIT;