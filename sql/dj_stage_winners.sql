-- SQL DJ Challenge
-- Goal: return the top-scoring DJ on each stage.
--
-- Learning levels:
--   1. INNER JOIN versus LEFT JOIN
--   2. Row multiplication and metric grain
--   3. Common table expressions (CTEs)
--   4. Window functions and DENSE_RANK

-- ============================================================
-- SETUP: CREATE THE TABLES
-- ============================================================

DROP TABLE IF EXISTS votes;
DROP TABLE IF EXISTS sets;
DROP TABLE IF EXISTS djs;

CREATE TABLE djs (
  dj_id   INTEGER PRIMARY KEY,
  dj_name VARCHAR(50) NOT NULL
);

CREATE TABLE sets (
  set_id INTEGER PRIMARY KEY,
  dj_id  INTEGER NOT NULL,
  stage  VARCHAR(20) NOT NULL
);

CREATE TABLE votes (
  vote_id INTEGER PRIMARY KEY,
  set_id  INTEGER NOT NULL,
  score   DECIMAL(3, 1) NOT NULL
);

-- ============================================================
-- SAMPLE DATA
-- ============================================================

INSERT INTO djs (dj_id, dj_name) VALUES
  (1, 'Neon Fox'),
  (2, 'Data Wave'),
  (3, 'Byte Beat'),
  (4, 'Luna Loop');

INSERT INTO sets (set_id, dj_id, stage) VALUES
  (101, 1, 'Main'),
  (102, 2, 'Main'),
  (103, 2, 'Neon'),
  (104, 3, 'Neon');

INSERT INTO votes (vote_id, set_id, score) VALUES
  (1, 101, 5.0),
  (2, 101, 4.0),
  (3, 102, 5.0),
  (4, 102, 5.0),
  (5, 102, 5.0),
  (6, 103, 3.0),
  (7, 103, 3.0),
  (8, 104, 4.0);

-- ============================================================
-- LEVEL 1: MATCH THE TABLES
-- ============================================================

-- INNER JOIN removes Luna Loop because she has no scheduled set.
-- Expected: 4 rows. Data Wave appears twice because Data Wave
-- performs once on Main and once on Neon.

SELECT
  d.dj_name,
  s.stage
FROM djs AS d
INNER JOIN sets AS s
  ON d.dj_id = s.dj_id
ORDER BY d.dj_id, s.set_id;

-- LEFT JOIN preserves every DJ. Luna Loop returns with NULL stage.
-- Expected: 5 rows.

SELECT
  d.dj_name,
  s.stage
FROM djs AS d
LEFT JOIN sets AS s
  ON d.dj_id = s.dj_id
ORDER BY d.dj_id, s.set_id;

-- ============================================================
-- LEVEL 2: PROTECT THE GRAIN
-- ============================================================

-- Wrong for the question, "How many sets received votes?"
-- Returns 8 because the joined grain is one row per vote.

SELECT COUNT(*) AS wrong_set_count
FROM sets AS s
INNER JOIN votes AS v
  ON s.set_id = v.set_id;

-- Correct set count.
-- Returns 4 because four distinct performances received votes.

SELECT COUNT(DISTINCT s.set_id) AS sets_with_votes
FROM sets AS s
INNER JOIN votes AS v
  ON s.set_id = v.set_id;

-- ============================================================
-- LEVELS 3 AND 4: NAME, AGGREGATE, AND RANK
-- ============================================================

WITH base_events AS (
  -- Grain: one row per vote for one performance.
  SELECT
    s.stage,
    d.dj_name,
    v.score
  FROM djs AS d
  INNER JOIN sets AS s
    ON d.dj_id = s.dj_id
  INNER JOIN votes AS v
    ON s.set_id = v.set_id
),

vote_scores AS (
  -- Grain: one row per DJ and stage.
  SELECT
    stage,
    dj_name,
    AVG(score) AS avg_score
  FROM base_events
  GROUP BY
    stage,
    dj_name
),

ranked AS (
  -- Ranking restarts for each stage.
  SELECT
    stage,
    dj_name,
    avg_score,
    DENSE_RANK() OVER (
      PARTITION BY stage
      ORDER BY avg_score DESC
    ) AS stage_rank
  FROM vote_scores
)

SELECT
  stage,
  dj_name,
  avg_score
FROM ranked
WHERE stage_rank = 1
ORDER BY stage;

-- Expected final result:
-- Main | Data Wave | 5.0
-- Neon | Byte Beat | 4.0
