using System.Data.Common;
using GurpsShoppingApp.Core.Contracts;
using GurpsShoppingApp.Interfaces;
using GurpsShoppingApp.Models;

namespace GurpsShoppingApp.Screens;

public sealed class DatabaseTableScreen : MenuScreenBase
{
    private readonly IReadOnlyList<MenuOption> _options;
    private readonly string _schemaName;

    private DatabaseTableScreen(
        IDatabaseTableRepository tableRepository,
        string schemaName,
        IReadOnlyList<string> tables,
        Func<IMenuScreen> backScreen)
    {
        _schemaName = schemaName;
        var options = tables
            .Select(table => new MenuOption(
                table,
                navigator => navigator.NavigateTo(DatabaseRowEntryScreen.Load(
                    tableRepository,
                    _schemaName,
                    table,
                    () => Load(tableRepository, _schemaName, backScreen)))))
            .ToList();

        if (tables.Count == 0)
        {
            options.Add(new MenuOption("NO TABLES AVAILABLE", _ => { }));
        }

        options.Add(new MenuOption("GO BACK", navigator => navigator.NavigateTo(backScreen())));
        _options = options;
    }

    protected override IReadOnlyList<MenuOption> Options => _options;

    protected override string Title => $"SELECT TABLE - {_schemaName}";

    public static IMenuScreen Load(
        IDatabaseTableRepository tableRepository,
        string schemaName,
        Func<IMenuScreen> backScreen)
    {
        try
        {
            var tables = tableRepository.GetTablesAsync(schemaName).GetAwaiter().GetResult();
            return new DatabaseTableScreen(tableRepository, schemaName, tables, backScreen);
        }
        catch (DbException exception)
        {
            return new DatabaseNoticeScreen(
                $"Could not load tables for schema '{schemaName}': {exception.Message}",
                backScreen);
        }
    }
}
