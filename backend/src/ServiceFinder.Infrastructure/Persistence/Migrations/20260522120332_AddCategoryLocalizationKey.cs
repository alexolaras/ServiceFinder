using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace ServiceFinder.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddCategoryLocalizationKey : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "name_key",
                table: "service_categories",
                type: "character varying(100)",
                maxLength: 100,
                nullable: false,
                defaultValue: "");

            migrationBuilder.Sql("""
                update service_categories
                set name_key = case name
                    when 'Plumbing' then 'category_plumbing'
                    when 'Electrical' then 'category_electrical'
                    when 'Cleaning' then 'category_cleaning'
                    when 'Gardening' then 'category_gardening'
                    when 'Painting' then 'category_painting'
                    when 'Carpentry' then 'category_carpentry'
                    when 'Moving' then 'category_moving'
                    when 'HVAC' then 'category_hvac'
                    else name_key
                end;
                """);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "name_key",
                table: "service_categories");
        }
    }
}
