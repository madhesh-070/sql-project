CREATE DATABASE  SportsManagement_DB;

USE SportsManagement_DB;

-- DDL commands

CREATE TABLE Leagues (
    LeagueID INT PRIMARY KEY AUTO_INCREMENT,
    LeagueName VARCHAR(30) NOT NULL,
    Country VARCHAR(15)
);

DROP TABLE  Leagues;

CREATE TABLE Teams (
    TeamID INT PRIMARY KEY AUTO_INCREMENT,
    TeamName VARCHAR(30) NOT NULL,
    CoachName VARCHAR(25),
    HomeCity VARCHAR(30),
    LeagueID INT,
    FOREIGN KEY (LeagueID) REFERENCES Leagues(LeagueID)
);

DROP TABLE Teams;

CREATE TABLE Players (
    PlayerID INT PRIMARY KEY AUTO_INCREMENT,
    PlayerName VARCHAR(25) NOT NULL,
    TeamID INT,
    Position VARCHAR(30),
    Age INT,
    Goals INT ,
    Assists INT  ,
    MatchesPlayed INT ,
    FOREIGN KEY (TeamID) REFERENCES Teams(TeamID)
);

DROP TABLE Players;

CREATE TABLE Matches (
    MatchID INT PRIMARY KEY AUTO_INCREMENT,
    HomeTeamID INT,
    AwayTeamID INT,
    MatchDate DATE,
    LeagueID INT,
    FOREIGN KEY (HomeTeamID) REFERENCES Teams(TeamID),
    FOREIGN KEY (AwayTeamID) REFERENCES Teams(TeamID),
    FOREIGN KEY (LeagueID) REFERENCES Leagues(LeagueID)
);

DROP TABLE Matches;

CREATE TABLE Scores (
    ScoreID INT PRIMARY KEY AUTO_INCREMENT,
    MatchID INT,
    TeamID INT,
    GoalsScored INT,
    FOREIGN KEY (MatchID) REFERENCES Matches(MatchID),
    FOREIGN KEY (TeamID) REFERENCES Teams(TeamID)
);

DROP TABLE Scores;

Truncate table Matches;

-- DML commands

INSERT INTO Leagues (LeagueName, Country)
VALUES
('Premier League', 'England'),
('La Liga', 'Spain'),
('Serie A', 'Italy'),
('Bundesliga', 'Germany'),
('Ligue 1', 'France');

SELECT * FROM Leagues;

INSERT INTO Teams (TeamName, CoachName, HomeCity, LeagueID)
VALUES
('Manchester United', 'Erik Ten Hag', 'Manchester', 1),
('Liverpool', 'Jurgen Klopp', 'Liverpool', 1),
('Real Madrid', 'Carlo Ancelotti', 'Madrid', 2),
('Barcelona', 'Xavi', 'Barcelona', 2),
('Juventus', 'Massimiliano Allegri', 'Turin', 3);

SELECT * FROM  Teams;

INSERT INTO Players (PlayerName, TeamID, Position, Age, Goals, Assists, MatchesPlayed)
VALUES
('Cristiano Ronaldo', 1, 'Forward', 38, 2, 0, 1),
('Bruno Fernandes', 1, 'Midfielder', 27, 1, 2, 1),
('Mohamed Salah', 2, 'Forward', 30, 1, 1, 1),
('Karim Benzema', 3, 'Forward', 35, 3, 0, 1),
('Lionel Messi', 4, 'Forward', 36, 2, 1, 1);

SELECT * FROM Players;

INSERT INTO Matches (HomeTeamID, AwayTeamID, MatchDate, LeagueID)
VALUES
(1, 2, '2024-05-07', 1),
(3, 4, '2024-05-12', 2),
(5, 1, '2024-05-18', 3),
(2, 3, '2024-05-08', 1),
(4, 5, '2024-05-17', 2);

SELECT * FROM Matches;

INSERT INTO Scores (MatchID, TeamID, GoalsScored)
VALUES
(1, 1, 2),
(1, 2, 1),
(2, 3, 3),
(2, 4, 2),
(3, 5, 1),
(3, 1, 2),
(4, 2, 1),
(4, 3, 0),
(5, 4, 3),
(5, 5, 2);

SELECT * FROM Scores;

ALTER TABLE Players ADD COLUMN Nationality VARCHAR(30);

ALTER TABLE Teams MODIFY CoachName VARCHAR(50);

ALTER TABLE Scores CHANGE GoalsScored TotalGoals INT;

UPDATE Players SET Goals = 5 WHERE AGE = 38;

DELETE FROM Teams WHERE TeamName = 'Juventus';

SELECT * FROM Players WHERE Age > 30;

SELECT PlayerName, Goals FROM Players ORDER BY Goals DESC LIMIT 3;

-- AGGREGATE FUNCTION 

SELECT TeamID, SUM(Goals) AS TotalGoals FROM Players GROUP BY TeamID;

SELECT TeamID, SUM(Goals) AS TotalGoals 
FROM Players GROUP BY TeamID HAVING SUM(Goals) > 2;

SELECT TeamID, COUNT(PlayerID) AS TotalPlayers
FROM Players
GROUP BY TeamID;

SELECT TeamID, AVG(Goals) AS AverageGoals
FROM Players
GROUP BY TeamID;

SELECT PlayerName, Goals
FROM Players
WHERE Goals = (SELECT MAX(Goals) FROM Players);

SELECT PlayerName, Age
FROM Players
WHERE Age = (SELECT MIN(Age) FROM Players);

-- view TABLE 

CREATE VIEW PlayerStats AS
SELECT PlayerName, Goals, Assists FROM Players;

SELECT * FROM Playerstats;

--  JOINS

-- INNER JOINS

SELECT p.PlayerName, t.TeamName
FROM Players p
INNER JOIN Teams t ON p.TeamID = t.TeamID;

-- LEFT JOINS

SELECT t.TeamName, p.PlayerName
FROM Teams t
LEFT JOIN Players p ON t.TeamID = p.TeamID;

-- RIGHT JOIN

SELECT p.PlayerName, t.TeamName
FROM Players p
RIGHT JOIN Teams t ON p.TeamID = t.TeamID;

-- CROSS JOIN

SELECT p.PlayerName, t.TeamName
FROM Players p
CROSS JOIN Teams t;

-- FULL OUTER JOIN

SELECT p.PlayerName, t.TeamName
FROM Players p
LEFT JOIN Teams t ON p.TeamID = t.TeamID

UNION
SELECT p.PlayerName, t.TeamName
FROM Players p
RIGHT JOIN Teams t ON p.TeamID = t.TeamID;

-- SUB QUERY

SELECT * FROM Players
WHERE Goals = (SELECT MAX(Goals) FROM Players);

-- STORED PROCEDURE

DELIMITER !!

CREATE PROCEDURE OlderThanAveragePlayers()
BEGIN
    SELECT PlayerName, Age, TeamID
    FROM Players
    WHERE Age > (
        SELECT AVG(Age) FROM Players
    );
END !!

DELIMITER ;

CALL OlderThanAveragePlayers();

-- TRIGGERS

CREATE TABLE PlayerAuditLog (
    AuditID INT AUTO_INCREMENT PRIMARY KEY,
    PlayerID INT,
    ActionType VARCHAR(10),
    OldPlayerName VARCHAR(50),
    NewPlayerName VARCHAR(50),
    OldAge INT,
    NewAge INT,
    UpdateTime TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER !!

CREATE TRIGGER trg_AfterPlayerUpdate
AFTER UPDATE ON Players
FOR EACH ROW
BEGIN
    INSERT INTO PlayerAuditLog (
        PlayerID,
        ActionType,
        OldPlayerName, NewPlayerName,
        OldAge, NewAge
    )
    VALUES (
        NEW.PlayerID,
        'UPDATE',
        OLD.PlayerName, NEW.PlayerName,
        OLD.Age, NEW.Age
    );
    
END !!

DELIMITER ;

UPDATE Players
SET Age = 39, PlayerName = 'Cristiano R.'
WHERE PlayerID = 1;

SELECT * FROM PlayerAuditLog;

DROP TRIGGER trg_AfterPlayerUpdate;

DROP TABLE PlayerAuditLog;

-- STRING FUNCTION

SELECT PlayerName, UPPER(PlayerName) AS Uppercase_Name FROM Players;

SELECT PlayerName, LOWER(PlayerName) AS Lowercase_Name FROM Players;

SELECT PlayerName, LENGTH(PlayerName) AS Name_Length FROM Players;

SELECT PlayerName, SUBSTRING(PlayerName, 1, 4) AS Short_Name FROM Players;

SELECT PlayerName, LEFT(PlayerName, 3) AS Left_Chars FROM Players;

SELECT PlayerName, RIGHT(PlayerName, 3) AS Right_Chars FROM Players;

SELECT TRIM('  Lionel Messi  ') AS Trimmed_Name;

SELECT LOCATE('Cristiano', 'Cristiano Ronaldo') AS Position_Found;

SELECT CONCAT('Cristiano', ' ', 'Ronaldo') AS Full_Name;

SELECT PlayerName, REVERSE(PlayerName) AS Reversed_Name FROM Players;

SELECT TeamName, LENGTH(TeamName) AS Name_Length, UPPER(TeamName) AS Upper_Team FROM Teams;

SELECT LeagueName, SUBSTRING(LeagueName, 1, 6) AS Sub_League, REVERSE(LeagueName) AS Reversed_League FROM Leagues;

-- Start a transaction

START TRANSACTION;

UPDATE Matches
SET MatchDate = '2025-08-20'
WHERE MatchID = 1;

SAVEPOINT after_1_update;

UPDATE Matches
SET MatchDate = '2025-08-21'
WHERE MatchID = 2;

SAVEPOINT after_2_update;

UPDATE Matches
SET MatchDate = '2025-08-22'
WHERE MatchID = 3;

ROLLBACK TO after_1_update;

COMMIT;








