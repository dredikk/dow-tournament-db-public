-- Какие пять партий от 20 минут длились дольше всего?
SELECT game_id, series_id, duration_sec
FROM game WHERE duration_sec >= 1200
ORDER BY duration_sec DESC, game_id LIMIT 5;
