-- Number of players per tournament
SELECT tournament_id, COUNT(*)
FROM tournament_players
GROUP BY tournament_id;

-- Result percentages of top players in 2025
SELECT
    players.player_id, players.first_name, players.last_name,
    COUNT(*) AS games_played_2025,
    ROUND(100.0 * COUNT(*) FILTER (
        WHERE (players.player_id = games.white_player_id AND games.end_result = '1-0')
           OR (players.player_id = games.black_player_id AND games.end_result = '0-1')
    ) / COUNT(*), 2) AS win_percentage,
    ROUND(100.0 * COUNT(*) FILTER (
        WHERE (players.player_id = games.white_player_id AND games.end_result = '0-1')
           OR (players.player_id = games.black_player_id AND games.end_result = '1-0')
    ) / COUNT(*), 2) AS loss_percentage,
    ROUND(100.0 * COUNT(*) FILTER (
        WHERE games.end_result = '1/2-1/2'
    ) / COUNT(*), 2) AS draw_percentage
FROM players 
JOIN games 
    ON players.player_id = games.white_player_id
    OR players.player_id = games.black_player_id
WHERE players.rating_december_2026 >= 2700
    AND games.game_day >= '2025-01-01'
    AND games.game_day <= '2025-12-31'
GROUP BY players.player_id
ORDER BY win_percentage DESC;

-- Compare instances of top players playing various first moves as White in recent classical games
SELECT players.player_id, players.first_name, players.last_name,
    COUNT(CASE WHEN openings.first_move = 'e4' THEN games.game_id END) as e4_games,
    COUNT(CASE WHEN openings.first_move = 'd4' THEN games.game_id END) as d4_games,
    COUNT(CASE WHEN openings.first_move = 'c4' THEN games.game_id END) as c4_games,
FROM players 
JOIN games 
    ON players.player_id = games.white_player_id
JOIN openings
    ON games.opening_id = openings.opening_id
WHERE players.rating_december_2026 >= 2700
    AND games.time_control_minutes >= 60
    AND games.game_day >= '2025-01-01'
GROUP BY players.player_id;

-- All tournaments featuring both Carlsen and Caruana
SELECT tournament_id, name
FROM tournaments
WHERE tournament_id IN (
    SELECT tournament_id
    FROM tournament_players
    JOIN players
        ON (tournament_players.player_id = players.player_id)
    WHERE players.first_name = 'Magnus'
        AND players.last_name = 'Carlsen'
)
AND tournament_id IN (
    SELECT tournament_id
    FROM tournament_players
    JOIN players
        ON (tournament_players.player_id = players.player_id)
    WHERE players.first_name = 'Fabiano'
        AND players.last_name = 'Caruana'
)
ORDER BY start_date DESC;
