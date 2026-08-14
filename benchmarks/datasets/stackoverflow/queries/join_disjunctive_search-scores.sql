-- Shape: Disjunctive Search across Normalized Hierarchy (With Scores & Ranking)
-- Join: users → stackoverflow_posts → comments
-- Description: Disjunctive (OR) full-text search across normalized relational tables with relevance score ranking.
--              This pattern represents the normalized relational equivalent of searching across
--              a single flattened/denormalized document (e.g., Elasticsearch index). In ParadeDB,
--              users can execute broad full-text searches across normalized table boundaries
--              without paying the storage, memory, or ingestion cost of denormalizing parent/child entities.
--              COALESCE is used for score summation so non-matching entities in an OR tuple do not nullify the total score.
-- Note:        We benchmark the "scores" variant separately from the "no scores" variant to track
--              the impact of scoring and top-K sorting on disjunctive join scans.
-- TODO:        Implement Block-Max WAND (BMW) scoring optimization for join scans: https://github.com/paradedb/paradedb/issues/5301

-- Query Info:
-- - 'python' selectivity:
--   - comments.text ||| 'python': ~220k matches
--   - stackoverflow_posts.title ||| 'python': ~170k matches
--   - users.about_me ||| 'python': ~24k matches

SET work_mem TO '4GB'; SET paradedb.enable_join_custom_scan TO off; SELECT
  users.id,
  stackoverflow_posts.id,
  comments.id,
  COALESCE(pdb.score(users.id), 0) + COALESCE(pdb.score(stackoverflow_posts.id), 0) + COALESCE(pdb.score(comments.id), 0) AS pdb_score
FROM
  users JOIN stackoverflow_posts ON users.id = stackoverflow_posts.owner_user_id JOIN comments ON comments.post_id = stackoverflow_posts.id
WHERE
  users.about_me ||| 'python' OR stackoverflow_posts.title ||| 'python' OR comments.text ||| 'python'
ORDER BY pdb_score DESC
LIMIT 1000;

SET work_mem TO '4GB'; SET paradedb.enable_join_custom_scan TO on; SELECT
  users.id,
  stackoverflow_posts.id,
  comments.id,
  COALESCE(pdb.score(users.id), 0) + COALESCE(pdb.score(stackoverflow_posts.id), 0) + COALESCE(pdb.score(comments.id), 0) AS pdb_score
FROM
  users JOIN stackoverflow_posts ON users.id = stackoverflow_posts.owner_user_id JOIN comments ON comments.post_id = stackoverflow_posts.id
WHERE
  users.about_me ||| 'python' OR stackoverflow_posts.title ||| 'python' OR comments.text ||| 'python'
ORDER BY pdb_score DESC
LIMIT 1000;

SET work_mem TO '4GB'; SET paradedb.enable_join_custom_scan TO on; SET paradedb.enable_range_partitioned_join TO on; SELECT
  users.id,
  stackoverflow_posts.id,
  comments.id,
  COALESCE(pdb.score(users.id), 0) + COALESCE(pdb.score(stackoverflow_posts.id), 0) + COALESCE(pdb.score(comments.id), 0) AS pdb_score
FROM
  users JOIN stackoverflow_posts ON users.id = stackoverflow_posts.owner_user_id JOIN comments ON comments.post_id = stackoverflow_posts.id
WHERE
  users.about_me ||| 'python' OR stackoverflow_posts.title ||| 'python' OR comments.text ||| 'python'
ORDER BY pdb_score DESC
LIMIT 1000;
