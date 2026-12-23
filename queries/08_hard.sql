-- Кто входит в первые пять позиций по призовым с учётом равенства сумм?
WITH totals AS (
 SELECT p.nickname, sum(x.prize_rub) AS rub
 FROM player p JOIN participant x USING (player_id)
 GROUP BY p.player_id HAVING sum(x.prize_rub) > 0
), rating AS (
 SELECT nickname, rub, dense_rank() OVER (ORDER BY rub DESC) AS pos
 FROM totals
)
SELECT pos, nickname, rub FROM rating WHERE pos <= 5
ORDER BY pos, nickname;
