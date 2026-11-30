CREATE TABLE SWIMMER (
	SwimmerID INT PRIMARY KEY,
    SwimmerName VARCHAR(100) NOT NULL,
    DOB DATE NOT NULL,
    Gender ENUM('male','female')
);
CREATE TABLE MEET (
	MeetID,
    MeetName,
    Location,
    StartDate,
    EndDate
);
CREATE TABLE EVENT (
	EventID
    Stroke
    Distance
    Gender
    AgeGroup
);
CREATE TABLE TEAM (
	TeamID
    TeamName
    Address
);
CREATE TABLE COACH (
	CoachID
    CoachName
);
CREATE TABLE SWIMMER_TEAM (
	SwimmerID
    JoinDate
    TeamID
    LeaveDate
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