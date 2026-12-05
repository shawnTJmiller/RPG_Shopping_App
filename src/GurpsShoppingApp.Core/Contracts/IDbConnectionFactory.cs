using System.Data.Common;

namespace GurpsShoppingApp.Core.Contracts;

public interface IDbConnectionFactory
{
    Task<DbConnection> CreateOpenConnectionAsync(CancellationToken cancellationToken = default);
}