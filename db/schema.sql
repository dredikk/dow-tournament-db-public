CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE race (
 race_id bigint GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_race PRIMARY KEY,
 name text NOT NULL CONSTRAINT uq_race_name UNIQUE CONSTRAINT ck_race_name CHECK (trim(name) <> '')
);
CREATE TABLE player (
 player_id bigint GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_player PRIMARY KEY,
 nickname text NOT NULL CONSTRAINT uq_player_nickname UNIQUE,
 country_code text NOT NULL,
 de_mmr smallint NOT NULL CONSTRAINT ck_player_mmr CHECK (de_mmr > 0),
 race_id bigint NOT NULL CONSTRAINT fk_player_race REFERENCES race ON DELETE RESTRICT ON UPDATE CASCADE,
 former_nickname text,
 clan text,
 CONSTRAINT ck_player_name CHECK (length(trim(nickname)) BETWEEN 2 AND 32),
 CONSTRAINT ck_player_country CHECK (country_code ~ '^[A-Z]{2}$'),
 CONSTRAINT ck_player_clan CHECK (length(trim(clan)) BETWEEN 2 AND 12)
);
CREATE TABLE tournament (
 tournament_id bigint GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_tournament PRIMARY KEY,
 title text NOT NULL CONSTRAINT uq_tournament_title UNIQUE,
 event_date date NOT NULL,
 organizer text NOT NULL,
 edition text NOT NULL CONSTRAINT ck_tournament_edition CHECK (edition IN ('DE','SS')),
 announced_rub integer CHECK (announced_rub >= 0),
 announced_usd integer CHECK (announced_usd >= 0),
 CONSTRAINT ck_tournament_text CHECK (trim(title) <> '' AND trim(organizer) <> '')
);
CREATE TABLE participant (
 tournament_id bigint NOT NULL,
 player_id bigint NOT NULL,
 place smallint NOT NULL,
 prize_rub numeric(10,2) NOT NULL DEFAULT 0,
 CONSTRAINT pk_participant PRIMARY KEY(tournament_id,player_id),
 CONSTRAINT fk_participant_tournament FOREIGN KEY(tournament_id) REFERENCES tournament ON DELETE CASCADE ON UPDATE CASCADE,
 CONSTRAINT fk_participant_player FOREIGN KEY(player_id) REFERENCES player ON DELETE RESTRICT ON UPDATE CASCADE,
 CONSTRAINT ck_participant_place CHECK (place IN (1,2,3,4,5,7,9,13,17)),
 CONSTRAINT ck_participant_prize CHECK (prize_rub >= 0)
);
CREATE TABLE series (
 series_id bigint GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_series PRIMARY KEY,
 tournament_id bigint NOT NULL,
 player_a_id bigint NOT NULL,
 player_b_id bigint NOT NULL,
 round_no smallint NOT NULL,
 slot_no smallint NOT NULL,
 best_of smallint NOT NULL,
 CONSTRAINT uq_series_slot UNIQUE(tournament_id,round_no,slot_no),
 CONSTRAINT fk_series_a FOREIGN KEY(tournament_id,player_a_id) REFERENCES participant ON DELETE CASCADE ON UPDATE CASCADE,
 CONSTRAINT fk_series_b FOREIGN KEY(tournament_id,player_b_id) REFERENCES participant ON DELETE CASCADE ON UPDATE CASCADE,
 CONSTRAINT ck_series_players CHECK (player_a_id <> player_b_id),
 CONSTRAINT ck_series_round CHECK (round_no BETWEEN 1 AND 13 AND slot_no BETWEEN 1 AND (ARRAY[8,8,8,4,4,4,2,2,2,1,1,1,1])[round_no]),
 CONSTRAINT ck_series_format CHECK (best_of IN (1,3,5))
);
CREATE TABLE map (
 map_id bigint GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_map PRIMARY KEY,
 name text NOT NULL CONSTRAINT uq_map_name UNIQUE CONSTRAINT ck_map_name CHECK (trim(name) <> '')
);
CREATE TABLE game (
 game_id bigint GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_game PRIMARY KEY,
 series_id bigint NOT NULL,
 game_no smallint NOT NULL,
 map_id bigint NOT NULL,
 race_a_id bigint NOT NULL,
 race_b_id bigint NOT NULL,
 winner_side char(1) NOT NULL,
 duration_sec integer NOT NULL,
 CONSTRAINT uq_game_number UNIQUE(series_id,game_no),
 CONSTRAINT fk_game_series FOREIGN KEY(series_id) REFERENCES series ON DELETE CASCADE ON UPDATE CASCADE,
 CONSTRAINT fk_game_map FOREIGN KEY(map_id) REFERENCES map ON DELETE RESTRICT ON UPDATE CASCADE,
 CONSTRAINT fk_game_race_a FOREIGN KEY(race_a_id) REFERENCES race ON DELETE RESTRICT ON UPDATE CASCADE,
 CONSTRAINT fk_game_race_b FOREIGN KEY(race_b_id) REFERENCES race ON DELETE RESTRICT ON UPDATE CASCADE,
 CONSTRAINT ck_game_number CHECK (game_no BETWEEN 1 AND 5),
 CONSTRAINT ck_game_winner CHECK (winner_side IN ('A','B')),
 CONSTRAINT ck_game_duration CHECK (duration_sec > 0)
);

ALTER TABLE public.series ADD CONSTRAINT ex_series_player_round
 EXCLUDE USING gist (
   tournament_id WITH =,
   round_no WITH =,
   (int8multirange(
      int8range(player_a_id, player_a_id, '[]'),
      int8range(player_b_id, player_b_id, '[]')
   )) WITH &&
 );
