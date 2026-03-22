namespace ServiceFinder.Domain.Exceptions;

public class BookingConflictException : DomainException
{
    public BookingConflictException()
        : base("The requested time slot conflicts with an existing booking.") { }
}
