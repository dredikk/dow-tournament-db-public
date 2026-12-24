\set ON_ERROR_STOP on
BEGIN;
SET LOCAL lock_timeout = '5s';
CREATE EXTENSION IF NOT EXISTS btree_gist;
DO $migration$
BEGIN
 IF NOT EXISTS (
   SELECT 1 FROM pg_constraint
   WHERE conrelid = 'public.series'::regclass
     AND conname = 'ex_series_player_round' AND contype = 'x'
 ) THEN
  ALTER TABLE public.series ADD CONSTRAINT ex_series_player_round
   EXCLUDE USING gist (
     tournament_id WITH =,
     round_no WITH =,
     (int8multirange(
        int8range(player_a_id, player_a_id, '[]'),
        int8range(player_b_id, player_b_id, '[]')
     )) WITH &&
   );
 END IF;
END $migration$;
COMMIT;
SELECT conname, contype FROM pg_constraint
WHERE conrelid='public.series'::regclass AND conname='ex_series_player_round';
