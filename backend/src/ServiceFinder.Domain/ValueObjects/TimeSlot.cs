namespace ServiceFinder.Domain.ValueObjects;

public class TimeSlot
{
    public TimeOnly Start { get; }
    public TimeOnly End { get; }

    private TimeSlot() { }

    public TimeSlot(TimeOnly start, TimeOnly end)
    {
        if (end <= start)
            throw new ArgumentException("End time must be after start time.");
        Start = start;
        End = end;
    }

    public bool OverlapsWith(TimeSlot other)
        => Start < other.End && other.Start < End;
}
