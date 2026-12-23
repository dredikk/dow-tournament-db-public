-- Кто выиграл каждый турнир и каков расчётный приз?
SELECT t.title, CASE WHEN t.title='Definitive Cup Final'
 THEN coalesce(p.former_nickname,p.nickname)
 ELSE p.nickname END AS winner, x.prize_rub
FROM participant x
JOIN tournament t USING (tournament_id)
JOIN player p USING (player_id)
WHERE x.place = 1 ORDER BY t.event_date, t.title;
