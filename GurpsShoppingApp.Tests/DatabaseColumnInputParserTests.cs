using GurpsShoppingApp.Core.Database;
using Xunit;

namespace GurpsShoppingApp.Tests;

public sealed class DatabaseColumnInputParserTests
{
    [Theory]
    [InlineData("T", true)]
    [InlineData("True", true)]
    [InlineData("true", true)]
    [InlineData("t", true)]
    [InlineData("F", false)]
    [InlineData("False", false)]
    [InlineData("false", false)]
    [InlineData("f", false)]
    public void TryParse_BitAcceptsTrueAndFalseText(string input, bool expected)
    {
        var column = CreateColumn("IsActive", "bit");

        var success = DatabaseColumnInputParser.TryParse(column, input, out var value, out var error);

        Assert.True(success);
        Assert.Null(error);
        Assert.Equal(expected, value);
    }

    [Theory]
    [InlineData("")]
    [InlineData("   ")]
    public void TryParse_BlankInputReturnsNull(string input)
    {
        var column = CreateColumn("Description", "nvarchar");

        var success = DatabaseColumnInputParser.TryParse(column, input, out var value, out var error);

        Assert.True(success);
        Assert.Null(value);
        Assert.Null(error);
    }

    [Fact]
    public void TryParse_IntegerRejectsNonNumericAndOutOfRangeValues()
    {
        var column = CreateColumn("ItemCategoryID", "int");

        Assert.False(DatabaseColumnInputParser.TryParse(column, "1.5", out _, out var decimalError));
        Assert.Contains("ItemCategoryID", decimalError);

        Assert.False(DatabaseColumnInputParser.TryParse(column, "2147483648", out _, out var rangeError));
        Assert.Contains("ItemCategoryID", rangeError);
    }

    [Fact]
    public void TryParse_IntegerReturnsTheParsedValue()
    {
        var column = CreateColumn("ItemCategoryID", "int");

        var success = DatabaseColumnInputParser.TryParse(column, "42", out var value, out var error);

        Assert.True(success);
        Assert.Null(error);
        Assert.Equal(42, value);
    }

    [Fact]
    public void TryParse_BitRejectsValuesOutsideTheDocumentedSet()
    {
        var column = CreateColumn("IsActive", "bit");

        Assert.False(DatabaseColumnInputParser.TryParse(column, "yes", out var value, out var error));
        Assert.Null(value);
        Assert.Contains("IsActive", error);
    }

    [Fact]
    public void TryParse_TextKeepsSqlLikeInputAsAValue()
    {
        const string input = "'; DROP TABLE [Equipment].[Items];--";
        var column = CreateColumn("Name", "nvarchar");

        var success = DatabaseColumnInputParser.TryParse(column, input, out var value, out var error);

        Assert.True(success);
        Assert.Null(error);
        Assert.Equal(input, value);
    }

    [Fact]
    public void DatabaseColumn_AutomaticallyGeneratedColumnsAreNotPrompted()
    {
        var identity = CreateColumn("ItemID", "int") with { IsIdentity = true };
        var computed = CreateColumn("Total", "decimal") with { IsComputed = true };
        var defaulted = CreateColumn("CreatedAt", "datetime2") with { HasDefault = true };
        var ordinary = CreateColumn("Name", "nvarchar");

        Assert.True(identity.IsAutomaticallyGenerated);
        Assert.True(computed.IsAutomaticallyGenerated);
        Assert.True(defaulted.IsAutomaticallyGenerated);
        Assert.False(ordinary.IsAutomaticallyGenerated);
    }

    private static DatabaseColumn CreateColumn(string name, string dataType)
    {
        return new DatabaseColumn(name, dataType, true, false, false, false, false, false, false);
    }
}
