CREATE TABLE players (
    player_id integer PRIMARY KEY,
    first_name varchar(50) NOT NULL,
    last_name varchar(50) NOT NULL,
    country varchar(50),
    rating_december_2026
    date_of_birth date
);

CREATE TABLE openings (
    opening_id integer PRIMARY KEY,
    name varchar(50) UNIQUE NOT NULL,
    first_move varchar(3)
);

CREATE TABLE tournaments (
    tournament_id integer PRIMARY KEY,
    name varchar(100) NOT NULL,
    city varchar(50),
    country varchar(50),
    number_of_rounds integer,
    winner_id integer REFERENCES players(player_id),
    start_date date NOT NULL,
    end_date date NOT NULL 
        CHECK (end_date >= start_date),
);

CREATE TABLE tournament_players (
    tournament_id integer REFERENCES tournaments(tournament_id),
    player_id integer REFERENCES players(player_id),
    PRIMARY KEY (tournament_id, player_id)
);

ALTER TABLE tournaments
    ADD CONSTRAINT winner_must_be_participant
    FOREIGN KEY (tournament_id, winner_id)
    REFERENCES tournament_players(tournament_id, player_id);

CREATE TABLE games (
    game_id integer PRIMARY KEY,
    white_player_id integer NOT NULL REFERENCES players(player_id),
    black_player_id integer NOT NULL REFERENCES players(player_id) 
        CHECK (white_player_id <> black_player_id),
    end_result varchar(10) NOT NULL CHECK (end_result IN ('1-0', '0-1', '1/2-1/2')),
    time_control_minutes integer NOT NULL 
        CHECK (time_control_minutes > 0),
    time_increment_seconds integer 
        CHECK (time_increment_seconds IS NULL OR  time_increment_seconds >= 0),
    opening_id integer REFERENCES openings(opening_id),
    tournament_id integer REFERENCES tournaments(tournament_id),
    round_number integer
        CHECK round_number > 0,
    FOREIGN KEY (tournament_id, white_player_id) 
        REFERENCES tournament_players(tournament_id, player_id),
    FOREIGN KEY (tournament_id, black_player_id) 
        REFERENCES tournament_players(tournament_id, player_id),
    game_day date
);