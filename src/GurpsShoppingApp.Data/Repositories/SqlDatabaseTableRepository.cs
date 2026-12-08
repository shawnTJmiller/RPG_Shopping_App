using System.Data.Common;
using GurpsShoppingApp.Core.Contracts;
using GurpsShoppingApp.Core.Database;

namespace GurpsShoppingApp.Data.Repositories;

public sealed class SqlDatabaseTableRepository : IDatabaseTableRepository
{
    private readonly IDbConnectionFactory _connectionFactory;

    public SqlDatabaseTableRepository(IDbConnectionFactory connectionFactory)
    {
        _connectionFactory = connectionFactory;
    }

    public async Task<IReadOnlyList<string>> GetSchemasAsync(
        CancellationToken cancellationToken = default)
    {
        await using var connection = await _connectionFactory.CreateOpenConnectionAsync(cancellationToken);
        await using var command = connection.CreateCommand();
        command.CommandText = """
            SELECT name
            FROM sys.schemas
            WHERE name NOT IN (N'sys', N'INFORMATION_SCHEMA')
            ORDER BY name;
            """;

        await using var reader = await command.ExecuteReaderAsync(cancellationToken);
        var schemas = new List<string>();
        while (await reader.ReadAsync(cancellationToken))
        {
            schemas.Add(reader.GetString(0));
        }

        return schemas;
    }

    public async Task<IReadOnlyList<string>> GetTablesAsync(
        string schemaName,
        CancellationToken cancellationToken = default)
    {
        await using var connection = await _connectionFactory.CreateOpenConnectionAsync(cancellationToken);
        await using var command = connection.CreateCommand();
        command.CommandText = """
            SELECT t.name
            FROM sys.tables AS t
            INNER JOIN sys.schemas AS s ON s.schema_id = t.schema_id
            WHERE s.name = @SchemaName AND t.is_ms_shipped = 0
            ORDER BY t.name;
            """;
        AddParameter(command, "@SchemaName", schemaName);

        await using var reader = await command.ExecuteReaderAsync(cancellationToken);
        var tables = new List<string>();
        while (await reader.ReadAsync(cancellationToken))
        {
            tables.Add(reader.GetString(0));
        }

        return tables;
    }

    public async Task<IReadOnlyList<DatabaseColumn>> GetColumnsAsync(
        string schemaName,
        string tableName,
        CancellationToken cancellationToken = default)
    {
        await using var connection = await _connectionFactory.CreateOpenConnectionAsync(cancellationToken);
        return await GetColumnsAsync(connection, schemaName, tableName, cancellationToken);
    }

    public async Task InsertRowAsync(
        string schemaName,
        string tableName,
        IReadOnlyDictionary<string, object?> values,
        CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(values);

        await using var connection = await _connectionFactory.CreateOpenConnectionAsync(cancellationToken);
        var columns = await GetColumnsAsync(connection, schemaName, tableName, cancellationToken);
        if (columns.Count == 0)
        {
            throw new InvalidOperationException($"Table [{schemaName}].[{tableName}] was not found or has no visible columns.");
        }

        var insertableColumns = columns.Where(column => !column.IsAutomaticallyGenerated).ToArray();
        var insertableNames = new HashSet<string>(
            insertableColumns.Select(column => column.Name),
            StringComparer.OrdinalIgnoreCase);

        var unknownColumn = values.Keys.FirstOrDefault(name => !insertableNames.Contains(name));
        if (unknownColumn is not null)
        {
            throw new ArgumentException($"Column '{unknownColumn}' cannot be inserted into.", nameof(values));
        }

        var missingColumn = insertableColumns.FirstOrDefault(column => !values.ContainsKey(column.Name));
        if (missingColumn is not null)
        {
            throw new ArgumentException($"No value was supplied for column '{missingColumn.Name}'.", nameof(values));
        }

        await using var command = connection.CreateCommand();
        var qualifiedTableName = $"{QuoteIdentifier(schemaName)}.{QuoteIdentifier(tableName)}";

        if (insertableColumns.Length == 0)
        {
            command.CommandText = $"INSERT INTO {qualifiedTableName} DEFAULT VALUES;";
        }
        else
        {
            var columnNames = new List<string>(insertableColumns.Length);
            var parameterNames = new List<string>(insertableColumns.Length);

            for (var index = 0; index < insertableColumns.Length; index++)
            {
                var column = insertableColumns[index];
                var parameterName = $"@Value{index}";
                columnNames.Add(QuoteIdentifier(column.Name));
                parameterNames.Add(parameterName);
                AddParameter(command, parameterName, values[column.Name]);
            }

            command.CommandText = $"""
                INSERT INTO {qualifiedTableName} ({string.Join(", ", columnNames)})
                VALUES ({string.Join(", ", parameterNames)});
                """;
        }

        await command.ExecuteNonQueryAsync(cancellationToken);
    }

    private static async Task<IReadOnlyList<DatabaseColumn>> GetColumnsAsync(
        DbConnection connection,
        string schemaName,
        string tableName,
        CancellationToken cancellationToken)
    {
        await using var command = connection.CreateCommand();
        command.CommandText = """
            SELECT c.name,
                   TYPE_NAME(c.system_type_id),
                   c.is_nullable,
                   c.is_identity,
                   c.is_computed,
                   CONVERT(bit, CASE WHEN c.default_object_id <> 0 THEN 1 ELSE 0 END),
                   c.generated_always_type,
                   c.is_hidden,
                   c.system_type_id
            FROM sys.columns AS c
            INNER JOIN sys.tables AS t ON t.object_id = c.object_id
            INNER JOIN sys.schemas AS s ON s.schema_id = t.schema_id
            WHERE s.name = @SchemaName AND t.name = @TableName AND t.is_ms_shipped = 0
            ORDER BY c.column_id;
            """;
        AddParameter(command, "@SchemaName", schemaName);
        AddParameter(command, "@TableName", tableName);

        await using var reader = await command.ExecuteReaderAsync(cancellationToken);
        var columns = new List<DatabaseColumn>();
        while (await reader.ReadAsync(cancellationToken))
        {
            var dataType = reader.IsDBNull(1) ? string.Empty : reader.GetString(1);
            columns.Add(new DatabaseColumn(
                reader.GetString(0),
                dataType,
                reader.GetBoolean(2),
                reader.GetBoolean(3),
                reader.GetBoolean(4),
                reader.GetBoolean(5),
                reader.GetByte(6) != 0,
                reader.GetBoolean(7),
                reader.GetByte(8) == 189));
        }

        return columns;
    }

    private static void AddParameter(DbCommand command, string name, object? value)
    {
        var parameter = command.CreateParameter();
        parameter.ParameterName = name;
        parameter.Value = value ?? DBNull.Value;
        command.Parameters.Add(parameter);
    }

    private static string QuoteIdentifier(string identifier)
    {
        return $"[{identifier.Replace("]", "]]", StringComparison.Ordinal)}]";
    }
}
