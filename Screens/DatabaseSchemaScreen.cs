using System.Data.Common;
using GurpsShoppingApp.Core.Contracts;
using GurpsShoppingApp.Interfaces;
using GurpsShoppingApp.Models;

namespace GurpsShoppingApp.Screens;

public sealed class DatabaseSchemaScreen : MenuScreenBase
{
    private readonly IReadOnlyList<MenuOption> _options;

    private DatabaseSchemaScreen(
        IDatabaseTableRepository tableRepository,
        IReadOnlyList<string> schemas,
        Func<IMenuScreen> backScreen)
    {
        var options = schemas
            .Select(schema => new MenuOption(
                schema,
                navigator => navigator.NavigateTo(DatabaseTableScreen.Load(
                    tableRepository,
                    schema,
                    () => Load(tableRepository, backScreen)))))
            .ToList();

        if (schemas.Count == 0)
        {
            options.Add(new MenuOption("NO SCHEMAS AVAILABLE", _ => { }));
        }

        options.Add(new MenuOption("GO BACK", navigator => navigator.NavigateTo(backScreen())));
        _options = options;
    }

    protected override IReadOnlyList<MenuOption> Options => _options;

    protected override string Title => "SELECT SCHEMA";

    public static IMenuScreen Load(
        IDatabaseTableRepository tableRepository,
        Func<IMenuScreen> backScreen)
    {
        try
        {
            var schemas = tableRepository.GetSchemasAsync().GetAwaiter().GetResult();
            return new DatabaseSchemaScreen(tableRepository, schemas, backScreen);
        }
        catch (DbException exception)
        {
            return new DatabaseNoticeScreen($"Could not load database schemas: {exception.Message}", backScreen);
        }
    }
}
