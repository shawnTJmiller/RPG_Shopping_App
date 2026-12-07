using System.Data.Common;
using GurpsShoppingApp.Core.Contracts;
using GurpsShoppingApp.Data.Configuration;
using Microsoft.Data.SqlClient;

namespace GurpsShoppingApp.Data.Connections;

public sealed class SqlConnectionFactory : IDbConnectionFactory
{
    private readonly string _connectionString;

    public SqlConnectionFactory(DatabaseOptions options)
    {
        _connectionString = options.BuildConnectionString();
    }

    public async Task<DbConnection> CreateOpenConnectionAsync(
        CancellationToken cancellationToken = default)
    {
        var connection = new SqlConnection(_connectionString);
        await connection.OpenAsync(cancellationToken);
        return connection;
    }
}