-- Кто победил в каждом финале и с каким счётом по партиям?
WITH score AS (
 SELECT s.series_id, s.tournament_id, s.player_a_id, s.player_b_id,
  count(*) FILTER (WHERE g.winner_side = 'A') AS a,
  count(*) FILTER (WHERE g.winner_side = 'B') AS b
 FROM series s JOIN game g USING (series_id)
 WHERE s.round_no = 13 GROUP BY s.series_id
)
SELECT t.title, CASE WHEN t.title='Definitive Cup Final'
 THEN coalesce(p.former_nickname,p.nickname)
 ELSE p.nickname END AS winner, greatest(a,b) AS won, least(a,b) AS lost
FROM score JOIN tournament t USING (tournament_id)
JOIN player p ON p.player_id =
 CASE WHEN a > b THEN player_a_id ELSE player_b_id END
ORDER BY t.event_date, t.title;
