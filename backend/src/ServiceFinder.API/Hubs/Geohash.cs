namespace ServiceFinder.API.Hubs;

/// <summary>
/// Geohash encoder. Precision 5 yields ~4.9km × 4.9km cells — small enough to
/// keep tile-scoped SignalR groups bounded, large enough that mobile viewports
/// usually intersect 4–9 tiles. Used to scope public map broadcasts so server
/// fanout stays O(viewers in tile) instead of O(all connected clients).
/// </summary>
public static class Geohash
{
    private const string Base32 = "0123456789bcdefghjkmnpqrstuvwxyz";

    public static string Encode(double latitude, double longitude, int precision = 5)
    {
        var latRange = (Min: -90.0, Max: 90.0);
        var lonRange = (Min: -180.0, Max: 180.0);
        var bits = 0;
        var bit = 0;
        var even = true;
        var hash = new char[precision];
        var hashLen = 0;

        while (hashLen < precision)
        {
            double mid;
            if (even)
            {
                mid = (lonRange.Min + lonRange.Max) / 2;
                if (longitude >= mid)
                {
                    bits = (bits << 1) | 1;
                    lonRange.Min = mid;
                }
                else
                {
                    bits <<= 1;
                    lonRange.Max = mid;
                }
            }
            else
            {
                mid = (latRange.Min + latRange.Max) / 2;
                if (latitude >= mid)
                {
                    bits = (bits << 1) | 1;
                    latRange.Min = mid;
                }
                else
                {
                    bits <<= 1;
                    latRange.Max = mid;
                }
            }

            even = !even;
            if (++bit == 5)
            {
                hash[hashLen++] = Base32[bits];
                bits = 0;
                bit = 0;
            }
        }

        return new string(hash);
    }
}
