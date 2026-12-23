-- Для учебной копии. Изменения индексов отменяются в конце транзакции.
BEGIN;
SET LOCAL lock_timeout='3s';
DROP INDEX ix_participant_player,ix_series_a,ix_series_b,ix_game_map,ix_game_race_a,ix_game_race_b,ix_game_duration;
\echo BEFORE
-- Какие турниры прошли в первом квартале 2026 года?
EXPLAIN (ANALYZE, BUFFERS) SELECT title, event_date, organizer
FROM tournament
WHERE event_date >= DATE '2026-01-01' AND event_date < DATE '2026-04-01'
ORDER BY event_date, title;
-- Какие пять партий от 20 минут длились дольше всего?
EXPLAIN (ANALYZE, BUFFERS) SELECT game_id, series_id, duration_sec
FROM game WHERE duration_sec >= 1200
ORDER BY duration_sec DESC, game_id LIMIT 5;
-- Из каких стран зарегистрированы игроки без клана?
EXPLAIN (ANALYZE, BUFFERS) SELECT DISTINCT country_code
FROM player WHERE clan IS NULL
ORDER BY country_code;
-- Сколько призовых получили первые и вторые места за все турниры?
EXPLAIN (ANALYZE, BUFFERS) SELECT place, sum(prize_rub) AS total_rub
FROM participant WHERE place IN (1,2)
GROUP BY place ORDER BY place;
-- Кто выиграл каждый турнир и сколько получил?
EXPLAIN (ANALYZE, BUFFERS) SELECT t.title, p.nickname, x.prize_rub
FROM participant x
JOIN tournament t USING (tournament_id)
JOIN player p USING (player_id)
WHERE x.place = 1 ORDER BY t.event_date, t.title;
-- Какие игроки участвовали менее пяти раз, включая новичков?
EXPLAIN (ANALYZE, BUFFERS) SELECT p.nickname, count(x.tournament_id) AS cups
FROM player p LEFT JOIN participant x USING (player_id)
GROUP BY p.player_id HAVING count(x.tournament_id) < 5
ORDER BY cups, p.nickname;
-- На каких картах сыграно минимум 25 партий и какова средняя длительность?
EXPLAIN (ANALYZE, BUFFERS) SELECT m.name, count(*) AS games,
       round(avg(g.duration_sec)/60,2) AS avg_min
FROM map m JOIN game g USING (map_id)
GROUP BY m.map_id HAVING count(*) >= 25
ORDER BY games DESC, m.name;
-- Кто входит в первые пять позиций по призовым с учётом равенства сумм?
EXPLAIN (ANALYZE, BUFFERS) WITH totals AS (
 SELECT p.nickname, sum(x.prize_rub) AS rub
 FROM player p JOIN participant x USING (player_id)
 GROUP BY p.player_id HAVING sum(x.prize_rub) > 0
), rating AS (
 SELECT nickname, rub, dense_rank() OVER (ORDER BY rub DESC) AS pos
 FROM totals
)
SELECT pos, nickname, rub FROM rating WHERE pos <= 5
ORDER BY pos, nickname;
-- Каков процент побед каждой расы без зеркальных партий?
EXPLAIN (ANALYZE, BUFFERS) WITH sides AS (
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
-- Кто победил в каждом финале и с каким счётом по партиям?
EXPLAIN (ANALYZE, BUFFERS) WITH score AS (
 SELECT s.series_id, s.tournament_id, s.player_a_id, s.player_b_id,
  count(*) FILTER (WHERE g.winner_side = 'A') AS a,
  count(*) FILTER (WHERE g.winner_side = 'B') AS b
 FROM series s JOIN game g USING (series_id)
 WHERE s.round_no = 4 GROUP BY s.series_id
)
SELECT t.title, p.nickname, greatest(a,b) AS won, least(a,b) AS lost
FROM score JOIN tournament t USING (tournament_id)
JOIN player p ON p.player_id =
 CASE WHEN a > b THEN player_a_id ELSE player_b_id END
ORDER BY t.event_date, t.title;
\ir indexes.sql
\echo AFTER
-- Какие турниры прошли в первом квартале 2026 года?
EXPLAIN (ANALYZE, BUFFERS) SELECT title, event_date, organizer
FROM tournament
WHERE event_date >= DATE '2026-01-01' AND event_date < DATE '2026-04-01'
ORDER BY event_date, title;
-- Какие пять партий от 20 минут длились дольше всего?
EXPLAIN (ANALYZE, BUFFERS) SELECT game_id, series_id, duration_sec
FROM game WHERE duration_sec >= 1200
ORDER BY duration_sec DESC, game_id LIMIT 5;
-- Из каких стран зарегистрированы игроки без клана?
EXPLAIN (ANALYZE, BUFFERS) SELECT DISTINCT country_code
FROM player WHERE clan IS NULL
ORDER BY country_code;
-- Сколько призовых получили первые и вторые места за все турниры?
EXPLAIN (ANALYZE, BUFFERS) SELECT place, sum(prize_rub) AS total_rub
FROM participant WHERE place IN (1,2)
GROUP BY place ORDER BY place;
-- Кто выиграл каждый турнир и сколько получил?
EXPLAIN (ANALYZE, BUFFERS) SELECT t.title, p.nickname, x.prize_rub
FROM participant x
JOIN tournament t USING (tournament_id)
JOIN player p USING (player_id)
WHERE x.place = 1 ORDER BY t.event_date, t.title;
-- Какие игроки участвовали менее пяти раз, включая новичков?
EXPLAIN (ANALYZE, BUFFERS) SELECT p.nickname, count(x.tournament_id) AS cups
FROM player p LEFT JOIN participant x USING (player_id)
GROUP BY p.player_id HAVING count(x.tournament_id) < 5
ORDER BY cups, p.nickname;
-- На каких картах сыграно минимум 25 партий и какова средняя длительность?
EXPLAIN (ANALYZE, BUFFERS) SELECT m.name, count(*) AS games,
       round(avg(g.duration_sec)/60,2) AS avg_min
FROM map m JOIN game g USING (map_id)
GROUP BY m.map_id HAVING count(*) >= 25
ORDER BY games DESC, m.name;
-- Кто входит в первые пять позиций по призовым с учётом равенства сумм?
EXPLAIN (ANALYZE, BUFFERS) WITH totals AS (
 SELECT p.nickname, sum(x.prize_rub) AS rub
 FROM player p JOIN participant x USING (player_id)
 GROUP BY p.player_id HAVING sum(x.prize_rub) > 0
), rating AS (
 SELECT nickname, rub, dense_rank() OVER (ORDER BY rub DESC) AS pos
 FROM totals
)
SELECT pos, nickname, rub FROM rating WHERE pos <= 5
ORDER BY pos, nickname;
-- Каков процент побед каждой расы без зеркальных партий?
EXPLAIN (ANALYZE, BUFFERS) WITH sides AS (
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
-- Кто победил в каждом финале и с каким счётом по партиям?
EXPLAIN (ANALYZE, BUFFERS) WITH score AS (
 SELECT s.series_id, s.tournament_id, s.player_a_id, s.player_b_id,
  count(*) FILTER (WHERE g.winner_side = 'A') AS a,
  count(*) FILTER (WHERE g.winner_side = 'B') AS b
 FROM series s JOIN game g USING (series_id)
 WHERE s.round_no = 4 GROUP BY s.series_id
)
SELECT t.title, p.nickname, greatest(a,b) AS won, least(a,b) AS lost
FROM score JOIN tournament t USING (tournament_id)
JOIN player p ON p.player_id =
 CASE WHEN a > b THEN player_a_id ELSE player_b_id END
ORDER BY t.event_date, t.title;
ROLLBACK;
