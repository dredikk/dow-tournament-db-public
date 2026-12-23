-- Какие турниры прошли в первом квартале 2026 года?
SELECT title, edition, event_date, organizer
FROM tournament
WHERE event_date >= DATE '2026-01-01' AND event_date < DATE '2026-04-01'
ORDER BY event_date, title;
