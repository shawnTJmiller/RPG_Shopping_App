using System.Globalization;

namespace GurpsShoppingApp.Core.Database;

public static class DatabaseColumnInputParser
{
    public static bool TryParse(
        DatabaseColumn column,
        string? input,
        out object? value,
        out string? error)
    {
        ArgumentNullException.ThrowIfNull(column);

        value = null;
        error = null;

        if (string.IsNullOrWhiteSpace(input))
        {
            return true;
        }

        var trimmedInput = input.Trim();
        switch (column.DataType.ToLowerInvariant())
        {
            case "bit":
                if (trimmedInput.Equals("t", StringComparison.OrdinalIgnoreCase)
                    || trimmedInput.Equals("true", StringComparison.OrdinalIgnoreCase))
                {
                    value = true;
                    return true;
                }

                if (trimmedInput.Equals("f", StringComparison.OrdinalIgnoreCase)
                    || trimmedInput.Equals("false", StringComparison.OrdinalIgnoreCase))
                {
                    value = false;
                    return true;
                }

                error = $"Enter T/True or F/False for {column.Name}, or leave it blank for NULL.";
                return false;

            case "tinyint":
                if (byte.TryParse(trimmedInput, NumberStyles.Integer, CultureInfo.InvariantCulture, out var byteValue))
                {
                    value = byteValue;
                    return true;
                }

                error = $"'{input}' is not a valid tinyint for {column.Name}.";
                return false;

            case "smallint":
                if (short.TryParse(trimmedInput, NumberStyles.Integer, CultureInfo.InvariantCulture, out var shortValue))
                {
                    value = shortValue;
                    return true;
                }

                error = $"'{input}' is not a valid smallint for {column.Name}.";
                return false;

            case "int":
            case "integer":
                if (int.TryParse(trimmedInput, NumberStyles.Integer, CultureInfo.InvariantCulture, out var intValue))
                {
                    value = intValue;
                    return true;
                }

                error = $"'{input}' is not a valid int for {column.Name}.";
                return false;

            case "bigint":
                if (long.TryParse(trimmedInput, NumberStyles.Integer, CultureInfo.InvariantCulture, out var longValue))
                {
                    value = longValue;
                    return true;
                }

                error = $"'{input}' is not a valid bigint for {column.Name}.";
                return false;

            default:
                value = input;
                return true;
        }
    }
}
