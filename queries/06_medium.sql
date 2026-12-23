-- Какие игроки участвовали менее пяти раз, включая новичков?
SELECT p.nickname, count(x.tournament_id) AS cups
FROM player p LEFT JOIN participant x USING (player_id)
GROUP BY p.player_id HAVING count(x.tournament_id) < 5
ORDER BY cups, p.nickname;
