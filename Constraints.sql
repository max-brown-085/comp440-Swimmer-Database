-- Makes sure time is correct
ALTER TABLE Race
ADD CONSTRAINT chk_minute_range
	CHECK (Minutes <= 59 AND Minutes >= 0),
ADD CONSTRAINT chk_second_range
	CHECK (Seconds <= 59 AND Seconds >= 0),
ADD CONSTRAINT chk_millisecond_range
	CHECK (Milliseconds <= 999 AND Milliseconds >= 0);