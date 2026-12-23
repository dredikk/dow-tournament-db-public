-- Кто выиграл каждый турнир и сколько получил?
SELECT t.title, p.nickname, x.prize_rub
FROM participant x
JOIN tournament t USING (tournament_id)
JOIN player p USING (player_id)
WHERE x.place = 1 ORDER BY t.event_date, t.title;
