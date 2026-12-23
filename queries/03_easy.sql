-- Из каких стран зарегистрированы игроки без клана?
SELECT DISTINCT country_code
FROM player WHERE clan IS NULL
ORDER BY country_code;
