CREATE TABLE SWIMMER (
	SwimmerID INT PRIMARY KEY,
    SwimmerName VARCHAR(100) NOT NULL,
    DOB DATE NOT NULL,
    Gender ENUM('male','female')
);
CREATE TABLE MEET (
	MeetID INT PRIMARY KEY,
    MeetName VARCHAR(100) NOT NULL,
    Location VARCHAR(100) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL
);
CREATE TABLE EVENT (
	EventID INT PRIMARY KEY,
    Stroke ENUM('backstroke', 'breaststroke','butterfly', 'freestyle', 'individual medley'),
    Distance int,
    Gender ENUM('male', 'female'),
    AgeGroup 
);
CREATE TABLE TEAM (
	TeamID INT PRIMARY KEY,
    TeamName VARCHAR(100),
    Address
);
CREATE TABLE COACH (
	CoachID INT PRIMARY KEY,
    CoachName VARCHAR(100)
);
CREATE TABLE SWIMMER_TEAM (
	SwimmerID INT
    JoinDate DATE
    TeamID INT 
    LeaveDate DATE
);
CREATE TABLE COACH_TEAM (
	CoachID
    TeamID
    JoinDate
    LeaveDate
);
CREATE TABLE COACH_SWIMMER (
	SwimmerID
    CoachID
);
CREATE TABLE RACE (
	SwimmerID,
    EventID,
    MeetID,
    Time,
    IsDisqualified BOOL
);
CREATE TABLE MEET_EVENT (
	EventID
    MeetID
);