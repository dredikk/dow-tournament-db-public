-- На каких картах сыграно минимум 25 партий и какова средняя длительность?
SELECT m.name, count(*) AS games,
       round(avg(g.duration_sec)/60,2) AS avg_min
FROM map m JOIN game g USING (map_id)
GROUP BY m.map_id HAVING count(*) >= 25
ORDER BY games DESC, m.name;
