using GurpsShoppingApp.Core.Contracts;
using GurpsShoppingApp.Core.Equipment;
using GurpsShoppingApp.Core.Shopping;

namespace GurpsShoppingApp.Data.Repositories;

public sealed class SqlMerchantInventoryRepository : IMerchantInventoryRepository
{
    private readonly IDbConnectionFactory _connectionFactory;

    public SqlMerchantInventoryRepository(IDbConnectionFactory connectionFactory)
    {
        _connectionFactory = connectionFactory;
    }

    public async Task<IReadOnlyList<MerchantInventoryItem>> GetInventoryAsync(
        int merchantId,
        CancellationToken cancellationToken = default)
    {
        await using var connection = await _connectionFactory.CreateOpenConnectionAsync(cancellationToken);
        await using var command = connection.CreateCommand();
        command.CommandText = """
            SELECT mi.MerchantInventoryID, mi.MerchantID, mi.Quantity, mi.SalePrice,
                   i.ItemID, i.ItemName, i.ItemCategoryID, i.BaseCost, i.BaseCostExpression,
                   i.Weight, i.WeightExpression, i.TechLevelID, i.LegalityClass, i.IsCustom
            FROM Shopping.MerchantInventory AS mi
            INNER JOIN Equipment.Items AS i ON i.ItemID = mi.ItemID
            WHERE mi.MerchantID = @MerchantID AND i.IsActive = 1
            ORDER BY i.ItemName, i.ItemID;
            """;
        AddParameter(command, "@MerchantID", merchantId);

        await using var reader = await command.ExecuteReaderAsync(cancellationToken);
        var inventory = new List<MerchantInventoryItem>();

        while (await reader.ReadAsync(cancellationToken))
        {
            var item = new EquipmentItem(
                reader.GetInt32(4),
                reader.GetString(5),
                reader.GetInt32(6),
                reader.IsDBNull(7) ? null : reader.GetDecimal(7),
                reader.IsDBNull(8) ? null : reader.GetString(8),
                reader.IsDBNull(9) ? null : reader.GetDecimal(9),
                reader.IsDBNull(10) ? null : reader.GetString(10),
                reader.IsDBNull(11) ? null : reader.GetInt32(11),
                reader.IsDBNull(12) ? null : reader.GetByte(12),
                reader.GetBoolean(13));

            inventory.Add(new MerchantInventoryItem(
                reader.GetInt32(0),
                reader.GetInt32(1),
                item,
                reader.GetInt32(2),
                reader.GetDecimal(3)));
        }

        return inventory;
    }

    private static void AddParameter(System.Data.Common.DbCommand command, string name, object value)
    {
        var parameter = command.CreateParameter();
        parameter.ParameterName = name;
        parameter.Value = value;
        command.Parameters.Add(parameter);
    }
}