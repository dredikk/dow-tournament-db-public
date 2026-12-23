-- Ожидается пустой результат. Проверяются итог матча, выбывание и финал.
WITH scores AS (
 SELECT s.series_id, s.tournament_id,s.player_a_id,s.player_b_id,s.round_no,s.best_of,
 count(*) FILTER(WHERE winner_side='A') AS a,
 count(*) FILTER(WHERE winner_side='B') AS b,
 max(game_no) AS last_no, count(DISTINCT map_id) AS maps,
 (array_agg(winner_side ORDER BY game_no DESC))[1] AS last_win
 FROM series s LEFT JOIN game g USING(series_id) GROUP BY s.series_id
), sides AS (
 SELECT tournament_id,series_id,round_no,player_a_id AS player_id,a>b AS won FROM scores
 UNION ALL
 SELECT tournament_id,series_id,round_no,player_b_id,b>a FROM scores
), stats AS (
 SELECT tournament_id,player_id,count(*) FILTER(WHERE NOT won) AS defeats,
 max(round_no) AS last_round,bool_or(round_no=13 AND won) AS champion,
 count(*)-count(DISTINCT round_no) AS repeated
 FROM sides GROUP BY tournament_id,player_id
)
SELECT 'series' AS problem,series_id AS id FROM scores
WHERE greatest(a,b)<>best_of/2+1 OR a=b OR a+b<>last_no OR a+b<>maps
 OR (a>b)<>(last_win='A')
UNION ALL
SELECT 'participant',p.player_id FROM participant p LEFT JOIN stats USING(tournament_id,player_id)
WHERE last_round IS NULL OR repeated<>0 OR (place>2 AND defeats<>2)
 OR (place=1 AND defeats>1) OR (place=2 AND defeats NOT BETWEEN 1 AND 2)
 OR place<>CASE last_round WHEN 13 THEN CASE WHEN champion THEN 1 ELSE 2 END
 WHEN 12 THEN 3 WHEN 11 THEN 4 WHEN 9 THEN 5 WHEN 8 THEN 7 WHEN 6 THEN 9
 WHEN 5 THEN 13 WHEN 3 THEN 17 ELSE -1 END
UNION ALL
SELECT 'bracket',tournament_id FROM participant GROUP BY tournament_id
HAVING count(*) NOT IN (16,24) OR count(*) FILTER(WHERE place=1)<>1
 OR count(*) FILTER(WHERE place=2)<>1
UNION ALL
SELECT 'ban',game_id FROM game JOIN series USING(series_id) JOIN tournament USING(tournament_id)
WHERE title='TaktikGarik Winter Cup' AND (race_a_id IN (3,4,8) OR race_b_id IN (3,4,8));
