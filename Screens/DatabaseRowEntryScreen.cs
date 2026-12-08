using System.Data.Common;
using GurpsShoppingApp.Core.Contracts;
using GurpsShoppingApp.Core.Database;
using GurpsShoppingApp.Interfaces;

namespace GurpsShoppingApp.Screens;

public sealed class DatabaseRowEntryScreen : IMenuScreen
{
    private readonly IDatabaseTableRepository _tableRepository;
    private readonly string _schemaName;
    private readonly string _tableName;
    private readonly IReadOnlyList<DatabaseColumn> _columns;
    private readonly Func<IMenuScreen> _backScreen;

    private DatabaseRowEntryScreen(
        IDatabaseTableRepository tableRepository,
        string schemaName,
        string tableName,
        IReadOnlyList<DatabaseColumn> columns,
        Func<IMenuScreen> backScreen)
    {
        _tableRepository = tableRepository;
        _schemaName = schemaName;
        _tableName = tableName;
        _columns = columns.Where(column => !column.IsAutomaticallyGenerated).ToArray();
        _backScreen = backScreen;
    }

    public static IMenuScreen Load(
        IDatabaseTableRepository tableRepository,
        string schemaName,
        string tableName,
        Func<IMenuScreen> backScreen)
    {
        try
        {
            var columns = tableRepository.GetColumnsAsync(schemaName, tableName).GetAwaiter().GetResult();
            if (columns.Count == 0)
            {
                return new DatabaseNoticeScreen(
                    $"No visible columns were found for [{schemaName}].[{tableName}].",
                    backScreen);
            }

            return new DatabaseRowEntryScreen(tableRepository, schemaName, tableName, columns, backScreen);
        }
        catch (DbException exception)
        {
            return new DatabaseNoticeScreen(
                $"Could not load columns for [{schemaName}].[{tableName}]: {exception.Message}",
                backScreen);
        }
    }

    public void Show(IMenuNavigator navigator)
    {
        Console.Clear();
        Console.WriteLine($"ADD ROW TO [{_schemaName}].[{_tableName}]");
        Console.WriteLine();

        var values = new Dictionary<string, object?>(StringComparer.OrdinalIgnoreCase);
        foreach (var column in _columns)
        {
            var suffix = column.IsNullable ? " (may be blank)" : string.Empty;
            while (true)
            {
                Console.Write($"{column.Name}{suffix}: ");
                var input = Console.ReadLine();
                if (input is null)
                {
                    navigator.NavigateTo(new DatabaseNoticeScreen(
                        "Input ended before all column values were collected. No row was inserted.",
                        _backScreen));
                    return;
                }

                if (DatabaseColumnInputParser.TryParse(column, input, out var value, out var error))
                {
                    values.Add(column.Name, value);
                    break;
                }

                Console.WriteLine(error);
            }
        }

        try
        {
            _tableRepository.InsertRowAsync(_schemaName, _tableName, values).GetAwaiter().GetResult();
            navigator.NavigateTo(new DatabaseNoticeScreen(
                $"Row inserted into [{_schemaName}].[{_tableName}].",
                _backScreen));
        }
        catch (DbException exception)
        {
            var failingColumn = _columns.FirstOrDefault(column =>
                exception.Message.Contains($"'{column.Name}'", StringComparison.OrdinalIgnoreCase)
                || exception.Message.Contains($"[{column.Name}]", StringComparison.OrdinalIgnoreCase));
            var message = failingColumn is null
                ? $"Insert failed for [{_schemaName}].[{_tableName}]. Check the submitted columns "
                  + $"({string.Join(", ", _columns.Select(column => column.Name))}). Database error: {exception.Message}"
                : $"Insert failed for column '{failingColumn.Name}'. Database error: {exception.Message}";

            navigator.NavigateTo(new DatabaseNoticeScreen(message, _backScreen));
        }
        catch (InvalidOperationException exception)
        {
            navigator.NavigateTo(new DatabaseNoticeScreen(
                $"Insert failed for [{_schemaName}].[{_tableName}]: {exception.Message}",
                _backScreen));
        }
        catch (ArgumentException exception)
        {
            navigator.NavigateTo(new DatabaseNoticeScreen(
                $"Insert failed for [{_schemaName}].[{_tableName}]: {exception.Message}",
                _backScreen));
        }
    }
}
