using GurpsShoppingApp.Core.Database;

namespace GurpsShoppingApp.Core.Contracts;

public interface IDatabaseTableRepository
{
    Task<IReadOnlyList<string>> GetSchemasAsync(CancellationToken cancellationToken = default);

    Task<IReadOnlyList<string>> GetTablesAsync(
        string schemaName,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<DatabaseColumn>> GetColumnsAsync(
        string schemaName,
        string tableName,
        CancellationToken cancellationToken = default);

    Task InsertRowAsync(
        string schemaName,
        string tableName,
        IReadOnlyDictionary<string, object?> values,
        CancellationToken cancellationToken = default);
}
