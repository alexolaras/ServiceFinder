using NetTopologySuite.Geometries;

namespace ServiceFinder.Domain.ValueObjects;

public class Location
{
    public double Latitude { get; }
    public double Longitude { get; }
    public Point Coordinates { get; }

    private Location() { Coordinates = null!; } // EF Core

    public Location(double latitude, double longitude)
    {
        if (latitude < -90 || latitude > 90)
            throw new ArgumentOutOfRangeException(nameof(latitude), "Latitude must be between -90 and 90.");
        if (longitude < -180 || longitude > 180)
            throw new ArgumentOutOfRangeException(nameof(longitude), "Longitude must be between -180 and 180.");

        Latitude = latitude;
        Longitude = longitude;
        // SRID 4326 = WGS 84 (GPS coordinate system)
        Coordinates = new Point(longitude, latitude) { SRID = 4326 };
    }
}
