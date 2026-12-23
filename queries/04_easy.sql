-- Сколько призовых начислено за первые и вторые места за все турниры?
SELECT place, sum(prize_rub) AS total_rub
FROM participant WHERE place IN (1,2)
GROUP BY place ORDER BY place;
