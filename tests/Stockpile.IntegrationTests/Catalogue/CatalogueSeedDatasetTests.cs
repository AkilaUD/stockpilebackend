using System.Text.Json;
using Stockpile.Api.Persistence;
using Stockpile.Domain.Enums;

namespace Stockpile.IntegrationTests.Catalogue;

/// <summary>
/// Guards the ApparelDotz catalogue seed against the failure that would stop the
/// API booting on a database that already holds units: the unit code is unique
/// and units survive a soft reset, so two spellings of one unit ("Kg" and
/// "Kilograms (kg)") must map to ONE code, and no code may appear twice.
/// Pure file/logic tests — no database needed.
/// </summary>
public sealed class CatalogueSeedDatasetTests
{
    [Theory]
    [InlineData("Kg", "kg")]
    [InlineData("Kilograms (kg)", "kg")]
    [InlineData("Meters", "m")]
    [InlineData("Meters (m)", "m")]
    [InlineData("Nos.", "each")]
    [InlineData("Yards", "yd")]
    [InlineData("Dozen", "dozen")]
    [InlineData("Cone", "cone")]
    public void Unit_labels_resolve_to_one_canonical_code(string label, string expectedCode)
    {
        Assert.Equal(expectedCode, CatalogueSeeder.UnitFromLabel(label).Code);
    }

    [Theory]
    [InlineData("Hour")]
    [InlineData("Day")]
    [InlineData("Month")]
    public void Service_durations_use_the_time_dimension(string label)
    {
        Assert.Equal(DimensionKind.Time, CatalogueSeeder.UnitFromLabel(label).DimensionKind);
    }

    [Fact]
    public void Standard_apparel_units_have_unique_codes_and_cover_the_trade_units()
    {
        string[] codes = CatalogueSeeder.StandardApparelUnits().Select(unit => unit.Code).ToArray();

        Assert.Equal(codes.Length, codes.Distinct(StringComparer.OrdinalIgnoreCase).Count());
        foreach (string required in new[] { "each", "kg", "m", "yd", "roll", "dozen", "cone", "set" })
        {
            Assert.Contains(required, codes);
        }
    }

    [Fact]
    public void Every_dataset_unit_label_maps_to_a_standard_unit()
    {
        HashSet<string> standard = CatalogueSeeder.StandardApparelUnits()
            .Select(unit => unit.Code)
            .ToHashSet(StringComparer.OrdinalIgnoreCase);

        using JsonDocument dataset = LoadCatalogue();
        var unmapped = new List<string>();
        foreach (JsonElement product in dataset.RootElement.GetProperty("products").EnumerateArray())
        {
            string? label = product.GetProperty("unit").GetString();
            if (!string.IsNullOrWhiteSpace(label) && !standard.Contains(CatalogueSeeder.UnitFromLabel(label).Code))
            {
                unmapped.Add(label);
            }
        }

        Assert.True(unmapped.Count == 0, "Unit labels outside the standard apparel units: " + string.Join(", ", unmapped.Distinct()));
    }

    [Fact]
    public void Dataset_references_resolve_and_numeric_specs_parse()
    {
        using JsonDocument dataset = LoadCatalogue();
        JsonElement root = dataset.RootElement;

        HashSet<string> categories = root.GetProperty("categories").EnumerateArray()
            .Select(c => c.GetProperty("path").GetString()!).ToHashSet(StringComparer.Ordinal);
        HashSet<string> suppliers = root.GetProperty("suppliers").EnumerateArray()
            .Select(s => s.GetProperty("slug").GetString()!).ToHashSet(StringComparer.Ordinal);

        string[] numericLabels = ["GSM", "Width (cm)", "MOQ", "Lead Time Days"];
        var failures = new List<string>();
        foreach (JsonElement product in root.GetProperty("products").EnumerateArray())
        {
            string slug = product.GetProperty("slug").GetString()!;
            if (!suppliers.Contains(product.GetProperty("supplierSlug").GetString()!))
            {
                failures.Add($"{slug}: unknown supplier");
            }

            JsonElement path = product.GetProperty("categoryPath");
            if (path.GetArrayLength() == 0 || !categories.Contains(path[path.GetArrayLength() - 1].GetProperty("slug").GetString()!))
            {
                failures.Add($"{slug}: unknown category");
            }

            foreach (JsonElement spec in product.GetProperty("specs").EnumerateArray())
            {
                string label = spec.GetProperty("label").GetString()!;
                string value = spec.GetProperty("value").GetString()!;
                if (numericLabels.Contains(label, StringComparer.OrdinalIgnoreCase)
                    && !decimal.TryParse(value, System.Globalization.NumberStyles.AllowDecimalPoint, System.Globalization.CultureInfo.InvariantCulture, out _))
                {
                    failures.Add($"{slug}: numeric spec '{label}' has non-numeric value '{value}'");
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    [Fact]
    public void Dataset_has_no_construction_vocabulary()
    {
        string json = LoadCatalogue().RootElement.GetRawText();
        foreach (string banned in new[] { "cement", "plumbing", "roofing", "flooring", "stockpile.lk" })
        {
            Assert.DoesNotContain(banned, json, StringComparison.OrdinalIgnoreCase);
        }
    }

    [Fact]
    public void Supplier_audience_uses_apparel_buyer_personas()
    {
        string[] names = Enum.GetNames<SupplierAudience>();

        Assert.Contains("Brands", names);
        Assert.Contains("Manufacturers", names);
        Assert.Contains("Merchandisers", names);
        Assert.Contains("SourcingAgents", names);
        Assert.Contains("Designers", names);
        Assert.Contains("Everyone", names);
        foreach (string legacy in new[] { "Contractors", "Architects", "Consultants", "Developers" })
        {
            Assert.DoesNotContain(legacy, names);
        }
    }

    private static JsonDocument LoadCatalogue()
    {
        DirectoryInfo? directory = new(AppContext.BaseDirectory);
        while (directory is not null && !File.Exists(Path.Combine(directory.FullName, "Stockpile.slnx")))
        {
            directory = directory.Parent;
        }

        string backendRoot = directory?.FullName
            ?? throw new InvalidOperationException("Could not locate Stockpile.slnx.");
        string path = Path.Combine(backendRoot, "tools", "catalogue-migrate", "out", "catalogue.json");
        Assert.True(File.Exists(path), $"Seed dataset not found at '{path}'.");
        return JsonDocument.Parse(File.ReadAllText(path));
    }
}
