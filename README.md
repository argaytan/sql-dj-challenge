# SQL DJ Challenge 🎧

Learn SQL through a four-level DJ challenge covering joins, row grain, common table expressions (CTEs), and window functions.

## The challenge

Return the top-scoring DJ on each stage.

To reach the final answer, the script walks through four levels:

1. Compare `INNER JOIN` and `LEFT JOIN`.
2. Detect row multiplication and protect the intended metric grain.
3. Organize transformations with named CTEs.
4. Rank DJs inside each stage with `DENSE_RANK()`.

## Tables and grain

| Table | One row represents |
| --- | --- |
| `djs` | One registered DJ |
| `sets` | One DJ performance |
| `votes` | One audience score for a performance |

After joining all three tables, one result row represents **one vote for one performance**. Keeping that sentence clear is the key to avoiding duplicate-count bugs.

## Quick start

The complete setup, sample data, demonstrations, and final solution are in one file:

[`sql/dj_stage_winners.sql`](sql/dj_stage_winners.sql)

### Option 1: Run in an online SQL playground

1. Open a PostgreSQL-compatible SQL playground.
2. Copy the contents of `sql/dj_stage_winners.sql`.
3. Run the script from top to bottom, or execute one labeled level at a time.

### Option 2: Run with PostgreSQL

Create or choose a practice database, then run:

```bash
psql -d your_database -f sql/dj_stage_winners.sql
```

### Option 3: Run with SQLite

```bash
sqlite3 sql_dj_challenge.db < sql/dj_stage_winners.sql
```

## Expected final result

| stage | dj_name | avg_score |
| --- | --- | ---: |
| Main | Data Wave | 5.0 |
| Neon | Byte Beat | 4.0 |

## Repository structure

```text
sql-dj-challenge/
├── sql/
│   └── dj_stage_winners.sql
├── .gitignore
├── LICENSE
└── README.md
```

## Video companion

This repository accompanies a beginner-friendly SQL tutorial that teaches each concept with a DJ-stage analogy and a hands-on demonstration.

After publishing the video, add its YouTube link here so viewers can move easily between the explanation and the runnable code.

## License

This project is available under the [MIT License](LICENSE). You may use and adapt the code for learning and teaching.
