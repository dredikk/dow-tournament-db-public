-- Каков процент побед каждой расы без зеркальных партий?
WITH sides AS (
 SELECT race_a_id AS race_id, winner_side = 'A' AS won
 FROM game WHERE race_a_id <> race_b_id
 UNION ALL
 SELECT race_b_id, winner_side = 'B'
 FROM game WHERE race_a_id <> race_b_id
)
SELECT r.name, count(*) AS played, count(*) FILTER (WHERE won) AS wins,
 round(100.0 * count(*) FILTER (WHERE won) / count(*), 2) AS win_pct
FROM sides JOIN race r USING (race_id)
GROUP BY r.race_id ORDER BY win_pct DESC, r.name;
