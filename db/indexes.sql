CREATE INDEX ix_participant_player ON participant(player_id);
CREATE INDEX ix_series_a ON series(tournament_id,player_a_id);
CREATE INDEX ix_series_b ON series(tournament_id,player_b_id);
CREATE INDEX ix_game_map ON game(map_id);
CREATE INDEX ix_game_race_a ON game(race_a_id);
CREATE INDEX ix_game_race_b ON game(race_b_id);
CREATE INDEX ix_game_duration ON game(duration_sec DESC,game_id);
CREATE INDEX ix_player_race ON player(race_id);
