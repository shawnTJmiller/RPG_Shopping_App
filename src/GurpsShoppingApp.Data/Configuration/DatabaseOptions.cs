using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;

namespace GurpsShoppingApp.Data.Configuration;

public sealed record DatabaseOptions(
    string Server,
    string Database,
    SqlAuthenticationMode Authentication)
{
    public static DatabaseOptions FromEnvironment()
    {
        return TryFromEnvironment()
            ?? throw new InvalidOperationException("Database connection settings are not configured.");
    }

    public static DatabaseOptions? TryFromEnvironment()
    {
        var environment = Environment.GetEnvironmentVariable("GURPS_ENVIRONMENT") ?? "Development";
        if (!new[] { "Development", "Staging", "Production" }.Contains(environment, StringComparer.OrdinalIgnoreCase))
        {
            throw new InvalidOperationException("GURPS_ENVIRONMENT must be Development, Staging, or Production.");
        }

        var suffix = environment.ToUpperInvariant();
        var server = GetEnvironmentSetting("GURPS_SQL_SERVER", suffix);
        var database = GetEnvironmentSetting("GURPS_SQL_DATABASE", suffix);
        var authenticationValue = GetEnvironmentSetting("GURPS_SQL_AUTHENTICATION", suffix);

        if (string.IsNullOrWhiteSpace(server) && string.IsNullOrWhiteSpace(database))
        {
            return null;
        }

        if (string.IsNullOrWhiteSpace(server) || string.IsNullOrWhiteSpace(database))
        {
            throw new InvalidOperationException(
                "Set GURPS_SQL_SERVER and GURPS_SQL_DATABASE for the selected environment.");
        }

        var authentication = string.IsNullOrWhiteSpace(authenticationValue)
            ? SqlAuthenticationMode.Windows
            : Enum.Parse<SqlAuthenticationMode>(authenticationValue, ignoreCase: true);

        return new DatabaseOptions(server, database, authentication);
    }

    public static DatabaseOptions? TryFromConfiguration(IConfiguration configuration, string environment)
    {
        if (!new[] { "Development", "Staging", "Production" }.Contains(environment, StringComparer.OrdinalIgnoreCase))
        {
            throw new InvalidOperationException("GURPS_ENVIRONMENT must be Development, Staging, or Production.");
        }

        var suffix = environment.ToUpperInvariant();
        var server = GetEnvironmentSetting("GURPS_SQL_SERVER", suffix)
            ?? configuration[$"Gurps:Database:{environment}:Server"]
            ?? configuration["Gurps:Database:Server"];
        var database = GetEnvironmentSetting("GURPS_SQL_DATABASE", suffix)
            ?? configuration[$"Gurps:Database:{environment}:Database"]
            ?? configuration["Gurps:Database:Database"];
        var authenticationValue = GetEnvironmentSetting("GURPS_SQL_AUTHENTICATION", suffix)
            ?? configuration[$"Gurps:Database:{environment}:Authentication"]
            ?? configuration["Gurps:Database:Authentication"];

        if (string.IsNullOrWhiteSpace(server) && string.IsNullOrWhiteSpace(database))
        {
            return null;
        }

        if (string.IsNullOrWhiteSpace(server) || string.IsNullOrWhiteSpace(database))
        {
            throw new InvalidOperationException(
                $"Set both server and database for the {environment} configuration.");
        }

        var authentication = string.IsNullOrWhiteSpace(authenticationValue)
            ? SqlAuthenticationMode.Windows
            : Enum.Parse<SqlAuthenticationMode>(authenticationValue, ignoreCase: true);

        return new DatabaseOptions(server, database, authentication);
    }

    private static string? GetEnvironmentSetting(string key, string suffix)
    {
        return Environment.GetEnvironmentVariable($"{key}_{suffix}")
            ?? Environment.GetEnvironmentVariable(key);
    }

    public string BuildConnectionString()
    {
        var builder = new SqlConnectionStringBuilder
        {
            DataSource = Server,
            InitialCatalog = Database,
            Encrypt = true,
            TrustServerCertificate = false,
            ConnectTimeout = 30
        };

        switch (Authentication)
        {
            case SqlAuthenticationMode.Windows:
                builder.IntegratedSecurity = true;
                break;
            case SqlAuthenticationMode.ActiveDirectoryDefault:
                builder.Authentication = SqlAuthenticationMethod.ActiveDirectoryDefault;
                break;
            case SqlAuthenticationMode.ActiveDirectoryManagedIdentity:
                builder.Authentication = SqlAuthenticationMethod.ActiveDirectoryManagedIdentity;
                break;
            default:
                throw new ArgumentOutOfRangeException(nameof(Authentication));
        }

        return builder.ConnectionString;
    }
}