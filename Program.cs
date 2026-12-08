using GurpsShoppingApp.Data.Configuration;
using GurpsShoppingApp.Data.Connections;
using GurpsShoppingApp.Data.Repositories;
using Microsoft.Extensions.Configuration;

namespace GurpsShoppingApp;

internal static class Program
{
    private static void Main(string[] args)
    {
        var environment = Environment.GetEnvironmentVariable("GURPS_ENVIRONMENT") ?? "Development";
        var configuration = new ConfigurationBuilder()
            .SetBasePath(AppContext.BaseDirectory)
            .AddJsonFile("appsettings.json", optional: true)
            .AddJsonFile($"appsettings.{environment}.json", optional: true)
            .AddJsonFile("appsettings.Local.json", optional: true)
            .AddEnvironmentVariables()
            .Build();
        var databaseOptions = DatabaseOptions.TryFromConfiguration(configuration, environment);
        var connectionFactory = databaseOptions is null
            ? null
            : new SqlConnectionFactory(databaseOptions);
        var equipmentCatalog = connectionFactory is null
            ? null
            : new SqlEquipmentCatalog(connectionFactory);
        var tableRepository = connectionFactory is null
            ? null
            : new SqlDatabaseTableRepository(connectionFactory);
        var host = new ApplicationHost(equipmentCatalog, tableRepository);
        host.Run();
    }
}
