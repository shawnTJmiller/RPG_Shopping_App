using GurpsShoppingApp.Data.Configuration;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using Xunit;

namespace GurpsShoppingApp.Tests;

public sealed class DatabaseOptionsTests
{
    [Fact]
    public void BuildConnectionString_UsesWindowsAuthenticationAndVerifiedTls()
    {
        var options = new DatabaseOptions("localhost", "GURPS_Dev", SqlAuthenticationMode.Windows);

        var connectionString = new SqlConnectionStringBuilder(options.BuildConnectionString());

        Assert.True(connectionString.IntegratedSecurity);
        Assert.True(connectionString.Encrypt);
        Assert.False(connectionString.TrustServerCertificate);
        Assert.Equal("GURPS_Dev", connectionString.InitialCatalog);
    }

    [Fact]
    public void BuildConnectionString_SupportsPasswordlessEntraAuthentication()
    {
        var options = new DatabaseOptions("sql.example", "GURPS_Staging", SqlAuthenticationMode.ActiveDirectoryDefault);

        var connectionString = new SqlConnectionStringBuilder(options.BuildConnectionString());

        Assert.Equal(SqlAuthenticationMethod.ActiveDirectoryDefault, connectionString.Authentication);
        Assert.True(connectionString.Encrypt);
        Assert.False(connectionString.TrustServerCertificate);
    }

    [Fact]
    public void TryFromEnvironment_PrefersSelectedEnvironmentSettings()
    {
        var originalValues = new Dictionary<string, string?>
        {
            ["GURPS_ENVIRONMENT"] = Environment.GetEnvironmentVariable("GURPS_ENVIRONMENT"),
            ["GURPS_SQL_SERVER_STAGING"] = Environment.GetEnvironmentVariable("GURPS_SQL_SERVER_STAGING"),
            ["GURPS_SQL_DATABASE_STAGING"] = Environment.GetEnvironmentVariable("GURPS_SQL_DATABASE_STAGING"),
            ["GURPS_SQL_AUTHENTICATION_STAGING"] = Environment.GetEnvironmentVariable("GURPS_SQL_AUTHENTICATION_STAGING"),
            ["GURPS_SQL_SERVER"] = Environment.GetEnvironmentVariable("GURPS_SQL_SERVER"),
            ["GURPS_SQL_DATABASE"] = Environment.GetEnvironmentVariable("GURPS_SQL_DATABASE"),
            ["GURPS_SQL_AUTHENTICATION"] = Environment.GetEnvironmentVariable("GURPS_SQL_AUTHENTICATION")
        };

        try
        {
            Environment.SetEnvironmentVariable("GURPS_ENVIRONMENT", "Staging");
            Environment.SetEnvironmentVariable("GURPS_SQL_SERVER_STAGING", "staging.example");
            Environment.SetEnvironmentVariable("GURPS_SQL_DATABASE_STAGING", "GURPS_Staging");
            Environment.SetEnvironmentVariable("GURPS_SQL_AUTHENTICATION_STAGING", "ActiveDirectoryDefault");

            var options = DatabaseOptions.TryFromEnvironment();

            Assert.NotNull(options);
            Assert.Equal("staging.example", options.Server);
            Assert.Equal("GURPS_Staging", options.Database);
            Assert.Equal(SqlAuthenticationMode.ActiveDirectoryDefault, options.Authentication);
        }
        finally
        {
            foreach (var originalValue in originalValues)
            {
                Environment.SetEnvironmentVariable(originalValue.Key, originalValue.Value);
            }
        }
    }

    [Fact]
    public void TryFromConfiguration_ReadsEnvironmentSpecificConfigurationSection()
    {
        var originalValues = new Dictionary<string, string?>
        {
            ["GURPS_SQL_SERVER_DEVELOPMENT"] = Environment.GetEnvironmentVariable("GURPS_SQL_SERVER_DEVELOPMENT"),
            ["GURPS_SQL_DATABASE_DEVELOPMENT"] = Environment.GetEnvironmentVariable("GURPS_SQL_DATABASE_DEVELOPMENT"),
            ["GURPS_SQL_AUTHENTICATION_DEVELOPMENT"] = Environment.GetEnvironmentVariable("GURPS_SQL_AUTHENTICATION_DEVELOPMENT"),
            ["GURPS_SQL_SERVER"] = Environment.GetEnvironmentVariable("GURPS_SQL_SERVER"),
            ["GURPS_SQL_DATABASE"] = Environment.GetEnvironmentVariable("GURPS_SQL_DATABASE"),
            ["GURPS_SQL_AUTHENTICATION"] = Environment.GetEnvironmentVariable("GURPS_SQL_AUTHENTICATION")
        };

        try
        {
            foreach (var key in originalValues.Keys)
            {
                Environment.SetEnvironmentVariable(key, null);
            }

                        using var jsonStream = new MemoryStream(System.Text.Encoding.UTF8.GetBytes("""
                                {
                                    "Gurps": {
                                        "Database": {
                                            "Development": {
                                                "Server": "localhost",
                                                "Database": "GURPS_Dev",
                                                "Authentication": "Windows"
                                            }
                                        }
                                    }
                                }
                                """));
                        var configuration = new ConfigurationBuilder().AddJsonStream(jsonStream).Build();

            var options = DatabaseOptions.TryFromConfiguration(configuration, "Development");

            Assert.NotNull(options);
            Assert.Equal("localhost", options.Server);
            Assert.Equal("GURPS_Dev", options.Database);
            Assert.Equal(SqlAuthenticationMode.Windows, options.Authentication);
        }
        finally
        {
            foreach (var originalValue in originalValues)
            {
                Environment.SetEnvironmentVariable(originalValue.Key, originalValue.Value);
            }
        }
    }

}