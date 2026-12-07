-- Database setup
DROP DATABASE swimmer_database;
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
    JoinDate DATE,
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
    JoinDate DATE,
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
    Time INT NOT NULL,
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
ALTER TABLE Race
ADD CONSTRAINT check_time
	CHECK (Time >= 0);

-- Correct range for age
ALTER TABLE Event
ADD CONSTRAINT chk_minage_maxage
	CHECK (MinAge <= MaxAge);

-- Sample Data    
INSERT INTO Swimmer 
	(SwimmerID, SwimmerName, DOB, Gender)
VALUES 
	(1, 'Ava Martinez', '2012-03-18', 'female'),
	(2, 'Liam Johnson', '2010-07-09', 'male'), 
	(3, 'Sofia Chen', '2012-11-21', 'female'),
	(4, 'Noah Williams', '2009-05-30', 'male'),
	(5, 'Mia Thompson', '2013-01-14', 'female'),
	(6, 'Emma Davis', '2012-09-02', 'female'),
	(7, 'Olivia Garcia', '2010-12-26', 'female'),
	(8, 'Lucas Brown', '2012-06-11', 'male'),
	(9, 'Jackson Miller', '2011-04-25', 'male'),
	(10, 'Chloe Wilson', '2011-10-03', 'female');
INSERT INTO Event (EventID, Stroke, Distance, Gender, MinAge, MaxAge)
VALUES 
	(1, 'freestyle', 50, 'female', 11, 12),
    (2, 'freestyle', 50, 'male', 11, 12),
    (3, 'backstroke', 100, 'female', 13, null),
    (4, 'butterfly', 200, 'male', 13, 14),
    (5, 'individual medley', 100, 'female', 5, 8),
    (6, 'breaststroke', 200, 'male', 13, null),
    (7, 'freestyle', 1650, 'female', 13, null),
    (8, 'individual medley', 400, 'male', 15, 16),
    (9, 'freestyle', 50, 'female', 13, 14),
    (10, 'freestyle', 1000, 'male', 10, null);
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
	(404, 303, '2025-01-01', NULL);
INSERT INTO Coach_Swimmer
	(SwimmerID, CoachID)
VALUES
	(1, 401),
	(2, 401),
	(3, 402),
	(4, 402),
	(5, 403),
	(6, 401),
	(7, 403),
	(8, 402),
	(9, 401),
	(10, 403); 
INSERT INTO Swimmer_Team
    (SwimmerID, JoinDate, TeamID, LeaveDate)
VALUES
    (1, '2025-10-20', 301, NULL),
    (2, '2025-03-13', 301, NULL),
    (3, '2025-04-01', 301, NULL),
    (4, '2025-01-04', 302, NULL),
    (5, '2025-05-07', 302, NULL),
    (6, '2025-11-01', 302, NULL),
    (7, '2025-09-09', 303, NULL),
    (8, '2025-09-09', 303, NULL);
INSERT INTO Meet_Event
    (EventID, MeetID)
VALUES
    -- Winter Splash Invitational
    (3, 101),
    (7, 101),
    (9, 101),
    (10, 101),
    -- Pacific Coast Championships
    (3, 102),
    (7, 102),
    (9, 102),
    (10, 102),
    -- Summer State Qualifier
    (3, 103),
    (7, 103),
    (9, 103),
    (10, 103);
INSERT INTO Race
    (SwimmerID, EventID, MeetID, Minutes, Seconds, Milliseconds, IsDisqualified)
VALUES
    -- Meet 101: Winter Splash Invitational

    -- Event 3: Female 100m backstroke
    (1, 3, 101, 1, 18, 420, FALSE),
    (3, 3, 101, 1, 20, 155, FALSE),
    (6, 3, 101, 1, 19, 870, FALSE),

    -- Event 7: Female 1650m freestyle
    (1, 7, 101, 18, 42, 300, FALSE),
    (3, 7, 101, 18, 55, 120, FALSE),
    (6, 7, 101, 19, 10, 640, FALSE),

    -- Event 9: Female 50m freestyle
    (1, 9, 101, 0, 31, 450, FALSE),
    (3, 9, 101, 0, 32, 210, FALSE),
    (6, 9, 101, 0, 33, 875, FALSE),

    -- Event 10: Male 1000m freestyle
    (2, 10, 101, 10, 15, 600, FALSE),
    (4, 10, 101, 10, 2, 340, FALSE),
    (8, 10, 101, 10, 28, 910, FALSE),

    -- Meet 102: Pacific Coast Championships

    -- Event 3: Female 100m backstroke
    (1, 3, 102, 1, 17, 980, FALSE),
    (3, 3, 102, 1, 19, 430, FALSE),
    (6, 3, 102, 1, 18, 755, FALSE),

    -- Event 7: Female 1650m freestyle
    (1, 7, 102, 18, 30, 225, FALSE),
    (3, 7, 102, 18, 48, 900, FALSE),
    (6, 7, 102, 19, 3, 510, FALSE),

    -- Event 9: Female 50m freestyle
    (1, 9, 102, 0, 30, 875, FALSE),
    (3, 9, 102, 0, 31, 990, FALSE),
    (6, 9, 102, 0, 32, 640, FALSE),

    -- Event 10: Male 1000m freestyle
    (2, 10, 102, 10, 8, 450, FALSE),
    (4, 10, 102, 9, 58, 730, FALSE),
    (8, 10, 102, 10, 20, 115, FALSE),

    -- Meet 103: Summer State Qualifier

    -- Event 3: Female 100m backstroke
    (1, 3, 103, 1, 16, 340, FALSE),
    (3, 3, 103, 1, 18, 620, FALSE),
    (6, 3, 103, 1, 17, 905, TRUE),

    -- Event 7: Female 1650m freestyle
    (1, 7, 103, 18, 20, 700, FALSE),
    (3, 7, 103, 18, 35, 480, FALSE),
    (6, 7, 103, 18, 50, 215, FALSE),

    -- Event 9: Female 50m freestyle
    (1, 9, 103, 0, 30, 110, FALSE),
    (3, 9, 103, 0, 31, 550, FALSE),
    (6, 9, 103, 0, 32, 325, TRUE),

    -- Event 10: Male 1000m freestyle
    (2, 10, 103, 10, 1, 800, FALSE),
    (4, 10, 103, 9, 52, 490, FALSE),
    (8, 10, 103, 10, 12, 670, FALSE);
    
-- Demonstration Queries
-- Query 1
SELECT
	S.SwimmerID,
	S.SwimmerName,
	M.MeetName,
	E.Stroke,
	E.Distance,	
	CONCAT(
		LPAD(R.Minutes, 2, '0'), ':',
		LPAD(R.Seconds, 2, '0'), '.',
		LPAD(R.Milliseconds, 3, '0')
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
SELECT 
	S.SwimmerName,
	M.MeetName,
	M.StartDate,
	E.Stroke, 
	E.Distance,
	CONCAT(
		LPAD(R.Minutes, 2, '0'), ';',
		LPAD(R.Seconds, 2, '0'), '.',
		LPAD(R.Milliseconds, 3, '0')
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
SELECT 
	E.EventID,
	E.Stroke,
	E.Distance,
	E.Gender,
	E.MinAge,
	E.MaxAge,
	Count(*) AS TotalRaces,
	ROUND(
		AVG(
			R.Minutes * 60
			+ R.Seconds
			+ R.Milliseconds / 1000.0
		),
		3
	) AS AverageSeconds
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
SELECT
    S.SwimmerName,
    M.MeetName,
    E.Stroke,
    E.Distance,
    CONCAT(
        LPAD(R.Minutes, 2, '0'), ':',
        LPAD(R.Seconds, 2, '0'), '.',
        LPAD(R.Milliseconds, 3, '0')
    ) AS RaceTime
FROM Race R
JOIN Swimmer S
    ON R.SwimmerID = S.SwimmerID
JOIN Meet M
    ON R.MeetID = M.MeetID
JOIN `Event` E
    ON R.EventID = E.EventID
WHERE R.IsDisqualified = FALSE
AND (
    R.Minutes * 60
    + R.Seconds
    + R.Milliseconds / 1000.0
) <
(
    SELECT AVG(
        R2.Minutes * 60
        + R2.Seconds
        + R2.Milliseconds / 1000.0
    )
    FROM Race R2
    WHERE R2.EventID = R.EventID
    AND R2.MeetID = R.MeetID
    AND R2.IsDisqualified = FALSE
)
ORDER BY
    R.Minutes,
    R.Seconds,
    R.Milliseconds;
-- Query 6
SELECT
    S.SwimmerID,
    S.SwimmerName,
    E.Stroke,
    E.Distance,
    E.Gender,
    E.MinAge,
    E.MaxAge,
    CONCAT(
        LPAD(R.Minutes, 2, '0'), ':',
        LPAD(R.Seconds, 2, '0'), '.',
        LPAD(R.Milliseconds, 3, '0')
    ) AS RaceTime
FROM Race R
JOIN Swimmer S
    ON R.SwimmerID = S.SwimmerID
JOIN `Event` E
    ON R.EventID = E.EventID
WHERE E.Stroke = 'freestyle'
AND E.Distance = 1000
AND E.Gender = 'male'
AND E.MinAge = 10
AND E.MaxAge IS NULL
AND R.IsDisqualified = FALSE
ORDER BY
    R.Minutes,
    R.Seconds,
    R.Milliseconds;
    

-- Indexes

-- Easier to find personal best time for an event
CREATE INDEX idx_swimmer_time
ON Race (SwimmerID, EventID, isDisqualified, Time);

-- Used to find best times in a certain event. Records or leaderboard.
CREATE INDEX idx_event_time
ON Race (EventID, isDisqualified, Time);

-- Used for meet results
CREATE INDEX idx_meet_event_time
ON Race (MeetID, EventID, isDisqualified, Time);

-- Used for meets during a certain timeframe
CREATE INDEX idx_meet_date
ON Meet (StartDate, EndDate)

