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
    (6, '2025-011-01', 302, NULL),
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
