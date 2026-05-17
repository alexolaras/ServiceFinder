using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace ServiceFinder.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddBookingLocation : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<double>(
                name: "latitude",
                table: "bookings",
                type: "double precision",
                nullable: true);

            migrationBuilder.AddColumn<double>(
                name: "longitude",
                table: "bookings",
                type: "double precision",
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "latitude",
                table: "bookings");

            migrationBuilder.DropColumn(
                name: "longitude",
                table: "bookings");
        }
    }
}
