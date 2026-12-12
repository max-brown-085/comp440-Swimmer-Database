-- Database setup
DROP DATABASE IF EXISTS swimmer_database;
CREATE DATABASE swimmer_database;
USE swimmer_database;

-- Table Creation
CREATE TABLE Swimmer (
	SwimmerID INT PRIMARY KEY,
    SwimmerName VARCHAR(100) NOT NULL,
    DOB DATE NOT NULL,
    Gender ENUM('male','female') NOT NULL
);
CREATE TABLE Meet (
	MeetID INT PRIMARY KEY,
    MeetName VARCHAR(100) NOT NULL,
    StreetAddress VARCHAR(100) NOT NULL,
    City VARCHAR(100) NOT NULL,
    State VARCHAR(2) NOT NULL,
    ZIP VARCHAR(5) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL
);
CREATE TABLE Event (
	EventID INT PRIMARY KEY,
    Stroke ENUM('backstroke', 'breaststroke','butterfly', 'freestyle', 'individual medley') NOT NULL,
    Distance INT NOT NULL,
    Gender ENUM('male', 'female') NOT NULL,
    -- Replaced AgeGroup.
    MinAge INT NOT NULL,
    MaxAge INT
);
CREATE TABLE Team (
	TeamID INT PRIMARY KEY,
    TeamName VARCHAR(100) NOT NULL,
    StreetAddress VARCHAR(100) NOT NULL,
    City VARCHAR(100) NOT NULL,
    State VARCHAR(2) NOT NULL,
    ZIP VARCHAR(5) NOT NULL
);
CREATE TABLE Coach (
	CoachID INT PRIMARY KEY,
    CoachName VARCHAR(100) NOT NULL
);
CREATE TABLE Swimmer_Team (
	SwimmerID INT,
    JoinDate DATE NOT NULL,
    TeamID INT NOT NULL,
    LeaveDate DATE,
    PRIMARY KEY (SwimmerID, JoinDate),
    CONSTRAINT fk_swimmer_team
		FOREIGN KEY (SwimmerID) 
        REFERENCES Swimmer (SwimmerID),
    CONSTRAINT fk_team_swimmer
		FOREIGN KEY (TeamID) 
        REFERENCES Team (TeamID)
);
CREATE TABLE Coach_Team (
	CoachID INT,
    TeamID INT,
    JoinDate DATE NOT NULL,
    LeaveDate DATE,
    PRIMARY KEY (CoachID, TeamID, JoinDate),
    CONSTRAINT fk_coach_team
		FOREIGN KEY (CoachID) 
        REFERENCES Coach (CoachID),
	CONSTRAINT fk_team_coach
		FOREIGN KEY (TeamID) 
        REFERENCES TEAM (TeamID)
);
CREATE TABLE Coach_Swimmer (
	SwimmerID INT PRIMARY KEY,
    CoachID INT NOT NULL,
    CONSTRAINT fk_swimmer_coach
		FOREIGN KEY (SwimmerID) 
        REFERENCES SWIMMER(SwimmerID),
    CONSTRAINT fk_coach_swimmer
		FOREIGN KEY (CoachID) 
        REFERENCES Coach (CoachID)
);
CREATE TABLE Race (
	SwimmerID INT,
    EventID INT,
    MeetID INT,
    -- Changed time to be single value that represents time in milliseconds
    RaceTimeMs INT NOT NULL,
    IsDisqualified BOOL NOT NULL,
    PRIMARY KEY (SwimmerID, EventID, MeetID),
    CONSTRAINT fk_swimmer_race
		FOREIGN KEY (SwimmerID)
        REFERENCES Swimmer (SwimmerID),
    CONSTRAINT fk_event_race
		FOREIGN KEY (EventID)
        REFERENCES Event (EventID),
    CONSTRAINT fk_meet_race
		FOREIGN KEY (MeetID)
        REFERENCES Meet (MeetID)
);
CREATE TABLE Meet_Event (
	EventID INT,
    MeetID INT,
    PRIMARY KEY (EventID, MeetID),
    CONSTRAINT fk_event_meet
		FOREIGN KEY (EventID)
        REFERENCES Event (EventID),
	CONSTRAINT fk_meet_event
		FOREIGN KEY (MeetID)
        REFERENCES Meet (MeetID)
);

-- Constraints
-- Removed minute and second constraints because they were removed for one single time

-- Valid meet dates
ALTER TABLE Meet
ADD CONSTRAINT chk_meet_dates
	CHECK (StartDate <= EndDate);
    
-- Valid distance
ALTER TABLE Event
ADD CONSTRAINT chk_event_distance
	CHECK (
		Distance > 0
        AND MOD(Distance, 25) = 0
    );
    
-- Valid age range
ALTER TABLE Event
ADD CONSTRAINT chk_event_ages
	CHECK (
		MinAge >= 5
        AND (MaxAge IS NULL OR MaxAge >= MinAge)
    );
    
ALTER TABLE Coach_Team
ADD CONSTRAINT chk_coach_team_dates
CHECK (
	LeaveDate IS NULL OR JoinDate < LeaveDate
);

-- Event offered at meet only can be swum
ALTER TABLE Race
ADD CONSTRAINT fk_race_meet_event
FOREIGN KEY (EventID, MeetID)
REFERENCES Meet_Event (EventID, MeetID);

ALTER TABLE Race
ADD CONSTRAINT chk_race_time
CHECK (RaceTimeMS > 0);

-- Trigger for team overlap
DELIMITER //
CREATE TRIGGER prevent_team_overlap_insert
BEFORE INSERT ON Swimmer_Team
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Swimmer_Team ST
        WHERE ST.SwimmerID = NEW.SwimmerID
          AND ST.JoinDate < COALESCE(NEW.LeaveDate, '9999-12-31')
          AND COALESCE(ST.LeaveDate, '9999-12-31') > NEW.JoinDate
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'A swimmer cannot belong to two teams at the same time';
    END IF;
END//
DELIMITER ;

-- Trigger for swimmer having coach team and swimmer team match
DELIMITER //
CREATE TRIGGER check_swimmer_coach_team
BEFORE INSERT ON Coach_Swimmer
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM Swimmer_Team ST
        JOIN Coach_Team CT
            ON ST.TeamID = CT.TeamID
        WHERE ST.SwimmerID = NEW.SwimmerID
          AND CT.CoachID = NEW.CoachID
          AND ST.LeaveDate IS NULL
          AND CT.LeaveDate IS NULL
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'The swimmer and coach must currently belong to the same team';
    END IF;
END//
DELIMITER ;

-- Sample Data    
INSERT INTO Swimmer
    (SwimmerID, SwimmerName, DOB, Gender)
VALUES
-- Ages 5–8
(1, 'Ava Martinez', '2017-03-18', 'female'),
(2, 'Liam Johnson', '2018-07-09', 'male'),
(3, 'Sofia Chen', '2018-11-21', 'female'),
(4, 'Noah Williams', '2019-05-30', 'male'),
(5, 'Mia Thompson', '2019-01-14', 'female'),
(6, 'Ethan Davis', '2020-02-02', 'male'),

-- Ages 9–10
(7, 'Olivia Garcia', '2015-12-26', 'female'),
(8, 'Lucas Brown', '2015-06-11', 'male'),
(9, 'Chloe Wilson', '2016-10-03', 'female'),
(10, 'Jackson Miller', '2016-04-25', 'male'),
(11, 'Emma Taylor', '2016-09-02', 'female'),
(12, 'Benjamin Moore', '2015-02-15', 'male'),

-- Ages 11–12
(13, 'Grace Anderson', '2013-12-26', 'female'),
(14, 'Henry Thomas', '2013-05-30', 'male'),
(15, 'Lily Jackson', '2014-06-11', 'female'),
(16, 'James White', '2014-04-25', 'male'),
(17, 'Ella Harris', '2013-10-03', 'female'),
(18, 'William Martin', '2014-09-02', 'male'),

-- Ages 13 and older
(19, 'Scarlett Thompson', '2011-03-18', 'female'),
(20, 'Daniel Garcia', '2010-07-09', 'male'),
(21, 'Victoria Clark', '2012-11-21', 'female'),
(22, 'Matthew Lewis', '2011-05-30', 'male'),
(23, 'Natalie Walker', '2012-01-14', 'female'),
(24, 'Alexander Hall', '2010-02-15', 'male');

INSERT INTO Event 
	(EventID, Stroke, Distance, Gender, MinAge, MaxAge)
VALUES
-- Freestyle
(1, 'freestyle', 50, 'female', 5, 8),
(2, 'freestyle', 50, 'male', 5, 8),
(3, 'freestyle', 50, 'female', 9, 10),
(4, 'freestyle', 50, 'male', 9, 10),
(5, 'freestyle', 50, 'female', 11, 12),
(6, 'freestyle', 50, 'male', 11, 12),
(7, 'freestyle', 50, 'female', 13, NULL),
(8, 'freestyle', 50, 'male', 13, NULL),

-- Backstroke
(9, 'backstroke', 50, 'female', 5, 8),
(10, 'backstroke', 50, 'male', 5, 8),
(11, 'backstroke', 100, 'female', 9, 10),
(12, 'backstroke', 100, 'male', 9, 10),
(13, 'backstroke', 100, 'female', 11, 12),
(14, 'backstroke', 100, 'male', 11, 12),
(15, 'backstroke', 200, 'female', 13, NULL),
(16, 'backstroke', 200, 'male', 13, NULL),

-- Breaststroke
(17, 'breaststroke', 50, 'female', 5, 8),
(18, 'breaststroke', 50, 'male', 5, 8),
(19, 'breaststroke', 100, 'female', 9, 10),
(20, 'breaststroke', 100, 'male', 9, 10),
(21, 'breaststroke', 100, 'female', 11, 12),
(22, 'breaststroke', 100, 'male', 11, 12),
(23, 'breaststroke', 200, 'female', 13, NULL),
(24, 'breaststroke', 200, 'male', 13, NULL),

-- Butterfly
(25, 'butterfly', 50, 'female', 5, 8),
(26, 'butterfly', 50, 'male', 5, 8),
(27, 'butterfly', 100, 'female', 9, 10),
(28, 'butterfly', 100, 'male', 9, 10),
(29, 'butterfly', 100, 'female', 11, 12),
(30, 'butterfly', 100, 'male', 11, 12),
(31, 'butterfly', 200, 'female', 13, NULL),
(32, 'butterfly', 200, 'male', 13, NULL),

-- Individual medley
(33, 'individual medley', 100, 'female', 5, 8),
(34, 'individual medley', 100, 'male', 5, 8),
(35, 'individual medley', 200, 'female', 9, 10),
(36, 'individual medley', 200, 'male', 9, 10),
(37, 'individual medley', 200, 'female', 11, 12),
(38, 'individual medley', 200, 'male', 11, 12),
(39, 'individual medley', 400, 'female', 13, NULL),
(40, 'individual medley', 400, 'male', 13, NULL);
    
INSERT INTO Meet
	(MeetID, MeetName, StreetAddress, City, State, ZIP, StartDate, EndDate)
VALUES
	(101, 'Winter Splash Invitational', '125 Ocean Avenue', 'Los Angeles', 'CA', '90001', '2026-01-17', '2026-01-18'), 
	(102, 'Pacific Coast Championships', '410 Irvine Center Drive', 'Irvine', 'CA', '92618', '2026-03-20', '2026-03-22'),
	(103, 'Summer State Qualifier', '720 Harbor Boulevard', 'San Diego', 'CA', '92101', '2026-06-12', '2026-06-14');

INSERT INTO Team
	(TeamID, TeamName, StreetAddress, City, State, ZIP)
VALUES 
	(301, 'Pacific Wave Aquatics', '125 Ocean Avenue', 'Long Beach', 'CA', '90802'),
	(302, 'Metro Swim Club', '410 Central Avenue', 'Los Angeles', 'CA', '90012'),
	(303, 'Riverside Rapids', '88 Rapid Road', 'Riverside', 'CA', '92501');

INSERT INTO Coach
	(CoachID, CoachName)
VALUES
	(401, 'Daniel Anderson'),
	(402, 'Rachel Kim'),
	(403, 'Michael Wilson'),
	(404, 'Jennifer Lee');

INSERT INTO Coach_Team
	(CoachID, TeamID, JoinDate, LeaveDate)
VALUES
	(401, 301, '2022-08-01', NULL), 
	(402, 302, '2023-01-01', NULL),
	(403, 303, '2024-08-15', NULL), 
	(404, 303, '2025-01-01', NULL),
    (401, 302, '2024-07-01', NULL);

-- Current team memberships
INSERT INTO Swimmer_Team
    (SwimmerID, JoinDate, TeamID, LeaveDate)
VALUES
-- Team 301: Pacific Wave Aquatics
(1,  '2024-07-01', 301, NULL),
(2,  '2025-03-13', 301, NULL),
(7,  '2023-09-09', 301, NULL),
(8,  '2024-02-18', 301, NULL),
(13, '2023-07-01', 301, NULL),
(14, '2025-02-01', 301, NULL),
(19, '2022-09-25', 301, NULL),
(20, '2024-06-16', 301, NULL),

-- Team 302: Metro Swim Club
(3,  '2023-04-01', 302, NULL),
(4,  '2025-01-01', 302, NULL),
(9,  '2024-09-01', 302, NULL),
(10, '2025-06-22', 302, NULL),
(15, '2024-01-20', 302, NULL),
(16, '2025-04-14', 302, NULL),
(21, '2024-11-01', 302, NULL),
(22, '2025-02-12', 302, NULL),

-- Team 303: Riverside Rapids
(5,  '2024-05-07', 303, NULL),
(6,  '2023-09-01', 303, NULL),
(11, '2022-11-12', 303, NULL),
(12, '2024-10-05', 303, NULL),
(17, '2023-05-30', 303, NULL),
(18, '2025-08-11', 303, NULL),
(23, '2023-12-03', 303, NULL),
(24, '2024-07-19', 303, NULL),

-- Team history
(1, '2022-08-15', 302, '2024-06-30'),
(4, '2023-01-10', 301, '2024-12-31'),
(6, '2022-05-20', 302, '2023-08-31'),
(9, '2023-03-15', 303, '2024-08-31'),
(14, '2022-11-01', 303, '2025-01-31'),
(21, '2023-06-10', 301, '2024-10-31');

INSERT INTO Coach_Swimmer
	(SwimmerID, CoachID)
VALUES
	(1, 401),
	(2, 401),
	(3, 402),
	(4, 402),
	(5, 403),
	(6, 403),
	(7, 401),
	(8, 401),
	(9, 401),
	(10, 402),
	(11, 403),
	(12, 403),
	(13, 401),
	(14, 401),
	(15, 402),
	(16, 402),
	(17, 403),
	(18, 403),
	(19, 401),
	(20, 401),
	(21, 402),
	(22, 402),
	(23, 403),
	(24, 403);

INSERT INTO Meet_Event
    (EventID, MeetID)
VALUES
   -- Meet 101
	(1, 101),  
	(2, 101),  
	(11, 101),
	(12, 101),

	-- Meet 102
	(1, 102),  
	(2, 102),  
	(23, 102),
	(24, 102),

	-- Meet 103
	(1, 103),  
	(2, 103),  
	(27, 103),
	(28, 103); 

INSERT INTO Race
    (SwimmerID, EventID, MeetID, RaceTimeMs, IsDisqualified)
VALUES
    -- Meet 101, Event 1: Female 50m freestyle
	(1, 1, 101, 38250, FALSE),
	(3, 1, 101, 40120, FALSE),
	(5, 1, 101, 41780, FALSE),

	-- Meet 101, Event 2: Male 50m freestyle
	(2, 2, 101, 36500, FALSE),
	(4, 2, 101, 38900, FALSE),
	(6, 2, 101, 43050, FALSE),

	-- Meet 101, Event 11: Female 100m backstroke
	(7, 11, 101, 102300, FALSE),
	(9, 11, 101, 107850, FALSE),
	(11, 11, 101, 111420, FALSE),

	-- Meet 101, Event 12: Male 100m backstroke
	(8, 12, 101, 98700, FALSE),
	(10, 12, 101, 104250, FALSE),
	(12, 12, 101, 109900, FALSE),

	-- Meet 102 Event 1: Female 50m freestyle
	(1, 1, 102, 37500, FALSE),
	(3, 1, 102, 39400, FALSE),
	(5, 1, 102, 40900, FALSE),

	-- Meet 102, Event 2: Male 50m freestyle
	(2, 2, 102, 35800, FALSE),
	(4, 2, 102, 38050, FALSE),
	(6, 2, 102, 42100, FALSE),

	-- Meet 102, Event 23: Female 200m breaststroke
	(19, 23, 102, 178500, FALSE),
	(21, 23, 102, 184250, FALSE),
	(23, 23, 102, 190800, FALSE),

	-- Meet 102, Event 24: Male 200m breaststroke
	(20, 24, 102, 172900, FALSE),
	(22, 24, 102, 180600, FALSE),
	(24, 24, 102, 188450, FALSE),

	-- Meet 103, Event 1: Female 50m freestyle
	(1, 1, 103, 36900, FALSE),
	(3, 1, 103, 38800, FALSE),
	(5, 1, 103, 40250, FALSE),

	-- Meet 103, Event 2: Male 50m freestyle
	(2, 2, 103, 35100, FALSE),
	(4, 2, 103, 37400, FALSE),
	(6, 2, 103, 41500, FALSE),

	-- Meet 103, Event 27: Female 100m butterfly
	(7, 27, 103, 84200, FALSE),
	(9, 27, 103, 88750, FALSE),
	(11, 27, 103, 93100, FALSE),

	-- Meet 103, Event 28: Male 100m butterfly
	(8, 28, 103, 80150, FALSE),
	(10, 28, 103, 85600, FALSE),
	(12, 28, 103, 90850, FALSE);

-- Validation Testing
-- All are commented out because it causes error and stops running

-- Test 1
-- Test for Swimmer_Team overlap
-- INSERT INTO Swimmer_Team
--     (SwimmerID, JoinDate, TeamID, LeaveDate)
-- VALUES
--     (1, '2025-01-01', 302, NULL);

-- Test 2
-- Test for race not offered at meet
-- INSERT INTO Race
--     (SwimmerID, EventID, MeetID, RaceTimeMs, IsDisqualified)
-- VALUES
--     (1, 23, 101, 175000, FALSE);

-- Test 3
-- Test for valid RaceTimeMs
-- INSERT INTO Race
--     (SwimmerID, EventID, MeetID, RaceTimeMs, IsDisqualified)
-- VALUES
--     (1, 1, 101, 0, FALSE);

-- Test 4
-- Test that MinAge is less than MaxAge
-- INSERT INTO Event
--     (EventID, Stroke, Distance, Gender, MinAge, MaxAge)
-- VALUES
--     (41, 'backstroke', 50, 'male', 12, 10);

-- Test 5
-- Test meet StartDate and EndDate
-- INSERT INTO Meet
--     (MeetID, MeetName, StreetAddress, City, State, ZIP, StartDate, EndDate)
-- VALUES
--     (104, 'Test Meet', '123 Some Street', 'A city', 'CA',
--      '90000', '2026-05-20', '2026-05-18');

-- Test 6
-- Test that event distance is valid (multiple of 25)
-- Not listed as a business rule but events are multiples of 25 because of pool length
-- INSERT INTO Event
--     (EventID, Stroke, Distance, Gender, MinAge, MaxAge)
-- VALUES
--     (41, 'freestyle', 30, 'female', 9, 10);
    
    
-- Demonstration Queries

-- Query 1
-- All swimmers and event they swam at a specified meet
SELECT
	S.SwimmerID,
	S.SwimmerName,
	M.MeetName,
	E.Stroke,
	E.Distance,	
	CONCAT(
		LPAD(FLOOR(R.RaceTimeMs / 60000), 2, '0'), ':',
		LPAD(FLOOR(MOD(R.RaceTimeMs, 60000) / 1000), 2, '0'), '.',
		LPAD(MOD(R.RaceTimeMs, 1000), 3, '0')
	) AS RaceTime
FROM Race R
JOIN Swimmer S
	ON R.SwimmerID = S.SwimmerID
JOIN Meet M
	ON R.MeetID = M.MeetID
JOIN `Event` E
	ON R.EventID = E.EventID
WHERE M.MeetID = 101
ORDER BY S.SwimmerName, E.EventID;

-- Query 2
-- Times specified swimmer raced a specified event
-- Race history for one event
SELECT 
	S.SwimmerName,
	M.MeetName,
	M.StartDate,
	E.Stroke, 
	E.Distance,
	CONCAT(
		LPAD(FLOOR(R.RaceTimeMs / 60000), 2, '0'), ':',
		LPAD(FLOOR(MOD(R.RaceTimeMs, 60000) / 1000), 2, '0'), '.',
		LPAD(MOD(R.RaceTimeMs, 1000), 3, '0')
	) AS RaceTime,
	R.IsDisqualified
FROM Race R
JOIN Swimmer S
	ON R.SwimmerID = S.SwimmerID
JOIN Meet M
	ON R.MeetID = M.MeetID
JOIN `Event` E
	ON R.EventID = E.EventID
WHERE S.SwimmerID = 1
ORDER BY M.StartDate DESC, E.EventID;

-- Query 3
-- Average race time for all events
SELECT 
	E.EventID,
	E.Stroke,
	E.Distance,
	E.Gender,
	E.MinAge,
	E.MaxAge,
	Count(*) AS TotalRaces,
	ROUND(AVG(R.RaceTimeMs) / 1000.0, 3)
		AS AverageSeconds
FROM `Event` E
JOIN Race R 
	ON E.EventID = R.EventID
WHERE R.IsDisqualified = FALSE
GROUP BY
	E.EventID,
	E.Stroke,
	E.Distance,
	E.Gender,
	E.MinAge,
	E.MaxAge
ORDER BY E.EventID;

-- Query 4
-- Number of swimemrs on each team
SELECT
	T.TeamID,
	T.TeamName,
	COUNT(ST.SwimmerID) AS TotalSwimmers
FROM Team T
LEFT JOIN Swimmer_Team ST
ON T.TeamID = ST.TeamID
AND ST.LeaveDate IS NULL
GROUP BY
	T.TeamID,
	T.TeamName
ORDER BY TotalSwimmers DESC;

-- Query 5
-- Races faster than average for each event at a meet
SELECT
    S.SwimmerName,
    M.MeetName,
    E.Stroke,
    E.Distance,
	CONCAT(
		LPAD(FLOOR(R.RaceTimeMs / 60000), 2, '0'), ':',
		LPAD(FLOOR(MOD(R.RaceTimeMs, 60000) / 1000), 2, '0'), '.',
		LPAD(MOD(R.RaceTimeMs, 1000), 3, '0')
	) AS RaceTime
FROM Race R
JOIN Swimmer S
    ON R.SwimmerID = S.SwimmerID
JOIN Meet M
    ON R.MeetID = M.MeetID
JOIN `Event` E
    ON R.EventID = E.EventID
WHERE R.IsDisqualified = FALSE
AND 
	R.RaceTimeMs < (
		SELECT AVG(R2.RaceTimeMs)
		FROM Race R2
		WHERE R2.EventID = R.EventID
		AND R2.MeetID = R.MeetID
		AND R2.IsDisqualified = FALSE
	)
ORDER BY R.RaceTimeMs;

-- Query 6
-- Race histoty for the specified event
SELECT
    S.SwimmerID,
    S.SwimmerName,
    E.Stroke,
    E.Distance,
    E.Gender,
    E.MinAge,
    E.MaxAge,
	CONCAT(
		LPAD(FLOOR(R.RaceTimeMs / 60000), 2, '0'), ':',
		LPAD(FLOOR(MOD(R.RaceTimeMs, 60000) / 1000), 2, '0'), '.',
		LPAD(MOD(R.RaceTimeMs, 1000), 3, '0')
	) AS RaceTime
FROM Race R
JOIN Swimmer S
    ON R.SwimmerID = S.SwimmerID
JOIN `Event` E
    ON R.EventID = E.EventID
WHERE E.EventID = 1
AND R.IsDisqualified = FALSE
ORDER BY R.RaceTimeMs;

-- Query 7 
-- Which swimmers have at least three valid races, and for which current team?
SELECT
    S.SwimmerName,
    T.TeamName,
    COUNT(*) AS ValidRaces
FROM Swimmer S
JOIN Race R
    ON S.SwimmerID = R.SwimmerID
JOIN Swimmer_Team ST
    ON S.SwimmerID = ST.SwimmerID
    AND ST.LeaveDate IS NULL
JOIN Team T
    ON ST.TeamID = T.TeamID
WHERE R.IsDisqualified = FALSE
GROUP BY
    S.SwimmerID,
    S.SwimmerName,
    T.TeamName
HAVING COUNT(*) >= 3
ORDER BY ValidRaces DESC, S.SwimmerName;

-- Query 8 
-- What is each swimmer's personal best in each event?
SELECT
    S.SwimmerName,
    E.Stroke,
    E.Distance,
	CONCAT(
		LPAD(FLOOR(B.BestMs / 60000), 2, '0'), ':',
		LPAD(FLOOR(MOD(B.BestMs, 60000) / 1000), 2, '0'), '.',
		LPAD(MOD(B.BestMs, 1000), 3, '0')
	) AS PersonalBest
FROM (
    SELECT
        SwimmerID,
        EventID,
        MIN(RaceTimeMs) AS BestMs
    FROM Race
    WHERE IsDisqualified = FALSE
    GROUP BY SwimmerID, EventID
) B
JOIN Swimmer S
    ON B.SwimmerID = S.SwimmerID
JOIN `Event` E
    ON B.EventID = E.EventID
ORDER BY E.EventID, B.BestMs;
    

-- Indexes

-- Easier to find personal best time for an event
CREATE INDEX idx_swimmer_time
ON Race (SwimmerID, EventID, isDisqualified, RaceTimeMs);

-- Used to find best times in a certain event. Records or leaderboard.
CREATE INDEX idx_event_time
ON Race (EventID, isDisqualified, RaceTimeMs);

-- Used for meet results
CREATE INDEX idx_meet_event_time
ON Race (MeetID, EventID, isDisqualified, RaceTimeMs);

-- Used for meets during a certain timeframe
CREATE INDEX idx_meet_date
ON Meet (StartDate, EndDate);

-- Explain
EXPLAIN SELECT 
	S.SwimmerName,
	M.MeetName,
	M.StartDate,
	E.Stroke, 
	E.Distance,
	CONCAT(
		LPAD(FLOOR(R.RaceTimeMs / 60000), 2, '0'), ':',
		LPAD(FLOOR(MOD(R.RaceTimeMs, 60000) / 1000), 2, '0'), '.',
		LPAD(MOD(R.RaceTimeMs, 1000), 3, '0')
	) AS RaceTime,
	R.IsDisqualified
FROM Race R
JOIN Swimmer S
	ON R.SwimmerID = S.SwimmerID
JOIN Meet M
	ON R.MeetID = M.MeetID
JOIN `Event` E
	ON R.EventID = E.EventID
WHERE S.SwimmerID = 1
ORDER BY M.StartDate DESC, E.EventID;

-- Transaction Example: import all results for one meet
-- All of a meet's races are saved as one unit.
-- If only some races were saved, users might think a race was canceled or missed.
-- Concurrency: if two people import the same meet at once, the primary key on Race
-- makes the second import fail and roll back, so there are no duplicate or partial results.

-- Part A: successful import (COMMIT)
-- Meet used as example
INSERT INTO Meet
    (MeetID, MeetName, StreetAddress, City, State, ZIP, StartDate, EndDate)
VALUES
    (104, 'Fall Invitational', '300 Pool Lane', 'Long Beach', 'CA', '90802', '2026-10-10', '2026-10-11');

INSERT INTO Meet_Event
    (EventID, MeetID)
VALUES
    (1, 104),
    (2, 104);

START TRANSACTION;
INSERT INTO Race
    (SwimmerID, EventID, MeetID, RaceTimeMs, IsDisqualified)
VALUES
    -- Event 1: Female 50m freestyle, 5-8
    (1, 1, 104, 35900, FALSE),
    (3, 1, 104, 37200, FALSE),
    (5, 1, 104, 39100, FALSE),
    -- Event 2: Male 50m freestyle, 5-8
    (2, 2, 104, 34800, FALSE),
    (4, 2, 104, 37600, FALSE),
    (6, 2, 104, 41900, FALSE);

COMMIT;

-- Verify: all 6 races saved
SELECT
    S.SwimmerName,
    E.Stroke,
    E.Distance,
 	CONCAT(
		LPAD(FLOOR(R.RaceTimeMs / 60000), 2, '0'), ':',
		LPAD(FLOOR(MOD(R.RaceTimeMs, 60000) / 1000), 2, '0'), '.',
		LPAD(MOD(R.RaceTimeMs, 1000), 3, '0')
	) AS RaceTime,
    R.IsDisqualified
FROM Race R
JOIN Swimmer S
    ON R.SwimmerID = S.SwimmerID
JOIN `Event` E
    ON R.EventID = E.EventID
WHERE R.MeetID = 104
ORDER BY E.EventID, S.SwimmerName;

-- Part B: canceled import (counts go from 1 and 1 to 0 and 0 after ROLLBACK)
-- Test meet
INSERT INTO Meet
    (MeetID, MeetName, StreetAddress, City, State, ZIP, StartDate, EndDate)
VALUES
    (105, 'Canceled Import Meet', '1 Test St', 'Irvine', 'CA', '92618', '2026-11-14', '2026-11-14');

INSERT INTO Meet_Event
    (EventID, MeetID)
VALUES
    (1, 105);

START TRANSACTION;
INSERT INTO Race
    (SwimmerID, EventID, MeetID, RaceTimeMs, IsDisqualified)
VALUES
    (1, 1, 105, 36100, FALSE);

SELECT COUNT(*) AS RacesBeforeRollback
FROM Race 
WHERE MeetID = 105;

ROLLBACK;

SELECT COUNT(*) AS RacesAfterRollback
FROM Race 
WHERE MeetID = 105;

-- Part C: partial failure, run one statement at a time
-- The last race fails (Error 1452); ROLLBACK removes the partial import.

INSERT INTO Meet 
	(MeetID, MeetName, StreetAddress, City, State, ZIP, StartDate, EndDate)
VALUES 
	(106, 'Partial Import Meet', '2 Test St', 'Irvine', 'CA', '92618', '2026-12-05', '2026-12-05');
INSERT INTO Meet_Event 
	(EventID, MeetID) 
VALUES 
	(1, 106);
    
-- Run these individually
-- START TRANSACTION;
-- INSERT INTO Race 
-- 	(SwimmerID, EventID, MeetID, RaceTimeMs, IsDisqualified)
-- VALUES 
-- 	(1, 1, 106, 36000, FALSE);

-- INSERT INTO Race 
-- 	(SwimmerID, EventID, MeetID, RaceTimeMs, IsDisqualified)
-- VALUES 
-- 	(999, 1, 106, 37000, FALSE);

-- ROLLBACK;
-- SELECT COUNT(*) FROM Race WHERE MeetID = 106;

