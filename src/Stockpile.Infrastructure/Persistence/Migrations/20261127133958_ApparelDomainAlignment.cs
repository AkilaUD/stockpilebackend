using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Stockpile.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class ApparelDomainAlignment : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "CK_SupplierAudiencePolicies_Audience",
                table: "SupplierAudiencePolicies");

            migrationBuilder.RenameColumn(
                name: "SiteConditions",
                table: "RFQs",
                newName: "ProductionNotes");

            // Existing rows carry the old buyer personas; remap them before the new
            // check constraint is added so the migration is safe on a live database.
            migrationBuilder.Sql(
                """
                UPDATE [SupplierAudiencePolicies] SET [Audience] = CASE [Audience]
                    WHEN 'Contractors' THEN 'Manufacturers'
                    WHEN 'Architects' THEN 'Designers'
                    WHEN 'Consultants' THEN 'SourcingAgents'
                    WHEN 'Developers' THEN 'Brands'
                    ELSE [Audience] END;
                UPDATE [Suppliers] SET [DefaultAudiencePolicy] = CASE [DefaultAudiencePolicy]
                    WHEN 'Contractors' THEN 'Manufacturers'
                    WHEN 'Architects' THEN 'Designers'
                    WHEN 'Consultants' THEN 'SourcingAgents'
                    WHEN 'Developers' THEN 'Brands'
                    ELSE [DefaultAudiencePolicy] END;
                """);
            migrationBuilder.AddCheckConstraint(
                name: "CK_SupplierAudiencePolicies_Audience",
                table: "SupplierAudiencePolicies",
                sql: "[Audience] IN ('Brands', 'Manufacturers', 'Merchandisers', 'SourcingAgents', 'Everyone', 'Designers')");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "CK_SupplierAudiencePolicies_Audience",
                table: "SupplierAudiencePolicies");

            migrationBuilder.RenameColumn(
                name: "ProductionNotes",
                table: "RFQs",
                newName: "SiteConditions");

            migrationBuilder.Sql(
                """
                UPDATE [SupplierAudiencePolicies] SET [Audience] = CASE [Audience]
                    WHEN 'Manufacturers' THEN 'Contractors'
                    WHEN 'Designers' THEN 'Architects'
                    WHEN 'SourcingAgents' THEN 'Consultants'
                    WHEN 'Merchandisers' THEN 'Consultants'
                    WHEN 'Brands' THEN 'Developers'
                    ELSE [Audience] END;
                UPDATE [Suppliers] SET [DefaultAudiencePolicy] = CASE [DefaultAudiencePolicy]
                    WHEN 'Manufacturers' THEN 'Contractors'
                    WHEN 'Designers' THEN 'Architects'
                    WHEN 'SourcingAgents' THEN 'Consultants'
                    WHEN 'Merchandisers' THEN 'Consultants'
                    WHEN 'Brands' THEN 'Developers'
                    ELSE [DefaultAudiencePolicy] END;
                """);
            migrationBuilder.AddCheckConstraint(
                name: "CK_SupplierAudiencePolicies_Audience",
                table: "SupplierAudiencePolicies",
                sql: "[Audience] IN ('Contractors', 'Architects', 'Consultants', 'Developers', 'Everyone')");
        }
    }
}
