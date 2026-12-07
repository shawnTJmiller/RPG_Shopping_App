using GurpsShoppingApp.Core.Contracts;
using GurpsShoppingApp.Core.Equipment;

namespace GurpsShoppingApp.Data.Repositories;

public sealed class SqlEquipmentCatalog : IEquipmentCatalog
{
    private readonly IDbConnectionFactory _connectionFactory;

    public SqlEquipmentCatalog(IDbConnectionFactory connectionFactory)
    {
        _connectionFactory = connectionFactory;
    }

    public async Task<IReadOnlyList<EquipmentCategory>> GetCategoriesAsync(
        CancellationToken cancellationToken = default)
    {
        await using var connection = await _connectionFactory.CreateOpenConnectionAsync(cancellationToken);
        await using var command = connection.CreateCommand();
        command.CommandText = """
            SELECT ItemCategoryID, Name, Description
            FROM Equipment.ItemCategories
            WHERE IsActive = 1
            ORDER BY Name, ItemCategoryID;
            """;

        await using var reader = await command.ExecuteReaderAsync(cancellationToken);
        var categories = new List<EquipmentCategory>();

        while (await reader.ReadAsync(cancellationToken))
        {
            categories.Add(new EquipmentCategory(
                reader.GetInt32(0),
                reader.GetString(1),
                reader.IsDBNull(2) ? null : reader.GetString(2)));
        }

        return categories;
    }

    public async Task<IReadOnlyList<EquipmentItem>> GetByCategoryAsync(
        int categoryId,
        CancellationToken cancellationToken = default)
    {
        await using var connection = await _connectionFactory.CreateOpenConnectionAsync(cancellationToken);
        await using var command = connection.CreateCommand();
        command.CommandText = """
            SELECT ItemID, ItemName, ItemCategoryID, BaseCost, BaseCostExpression,
                   Weight, WeightExpression, TechLevelID, LegalityClass, IsCustom
            FROM Equipment.Items
            WHERE ItemCategoryID = @ItemCategoryID AND IsActive = 1
            ORDER BY ItemName, ItemID;
            """;
        AddParameter(command, "@ItemCategoryID", categoryId);

        await using var reader = await command.ExecuteReaderAsync(cancellationToken);
        var items = new List<EquipmentItem>();

        while (await reader.ReadAsync(cancellationToken))
        {
            items.Add(new EquipmentItem(
                reader.GetInt32(0),
                reader.GetString(1),
                reader.GetInt32(2),
                reader.IsDBNull(3) ? null : reader.GetDecimal(3),
                reader.IsDBNull(4) ? null : reader.GetString(4),
                reader.IsDBNull(5) ? null : reader.GetDecimal(5),
                reader.IsDBNull(6) ? null : reader.GetString(6),
                reader.IsDBNull(7) ? null : reader.GetInt32(7),
                reader.IsDBNull(8) ? null : reader.GetByte(8),
                reader.GetBoolean(9)));
        }

        return items;
    }

    private static void AddParameter(System.Data.Common.DbCommand command, string name, object value)
    {
        var parameter = command.CreateParameter();
        parameter.ParameterName = name;
        parameter.Value = value;
        command.Parameters.Add(parameter);
    }
}