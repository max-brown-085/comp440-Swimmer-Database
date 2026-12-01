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
    Minutes INT NOT NULL,
    Seconds INT NOT NULL,
    Milliseconds INT NOT NULL,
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