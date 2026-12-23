-- Результат должен быть пустым. Проверяем число партий, победителя и переход в следующий раунд.
WITH scores AS (
 SELECT s.series_id, s.tournament_id, s.round_no, s.slot_no,
        s.player_a_id, s.player_b_id, s.best_of,
        count(*) FILTER (WHERE winner_side='A') AS a,
        count(*) FILTER (WHERE winner_side='B') AS b,
        max(game_no) AS last_no
 FROM series s LEFT JOIN game g USING(series_id)
 GROUP BY s.series_id
), results AS (
 SELECT series_id,tournament_id,round_no,slot_no,best_of,a,b,last_no,
 CASE WHEN a>b THEN player_a_id ELSE player_b_id END AS winner,
 CASE WHEN a>b THEN player_b_id ELSE player_a_id END AS loser
 FROM scores
)
SELECT r.series_id AS invalid_series
FROM results r
JOIN participant w ON w.tournament_id=r.tournament_id AND w.player_id=r.winner
JOIN participant l ON l.tournament_id=r.tournament_id AND l.player_id=r.loser
LEFT JOIN series n ON n.tournament_id=r.tournament_id AND n.round_no=r.round_no+1
 AND n.slot_no=(r.slot_no+1)/2
WHERE greatest(a,b) <> r.best_of/2+1 OR a=b OR a+b<>last_no
 OR l.place <> power(2,4-r.round_no)+1
 OR (r.round_no=4 AND w.place<>1)
 OR (r.round_no<4 AND (n.series_id IS NULL OR winner NOT IN (n.player_a_id,n.player_b_id)));

