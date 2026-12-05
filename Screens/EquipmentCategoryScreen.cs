using System.Data.Common;
using GurpsShoppingApp.Core.Contracts;
using GurpsShoppingApp.Interfaces;
using GurpsShoppingApp.Models;

namespace GurpsShoppingApp.Screens;

public sealed class EquipmentCategoryScreen : MenuScreenBase
{
    private readonly IEquipmentCatalog _equipmentCatalog;
    private readonly IReadOnlyList<MenuOption> _options;

    public EquipmentCategoryScreen(IEquipmentCatalog equipmentCatalog)
    {
        _equipmentCatalog = equipmentCatalog;
        var options = new List<MenuOption>();

        try
        {
            var categories = _equipmentCatalog.GetCategoriesAsync().GetAwaiter().GetResult();
            if (categories.Count == 0)
            {
                options.Add(new MenuOption("NO CATEGORIES CONFIGURED", _ => { }));
            }
            else
            {
                options.AddRange(categories.Select(category => new MenuOption(
                    category.Name,
                    navigator => navigator.NavigateTo(new EquipmentListScreen(_equipmentCatalog, category)))));
            }
        }
        catch (DbException)
        {
            options.Add(new MenuOption("CATALOG UNAVAILABLE", _ => { }));
        }

        options.Add(new MenuOption("BACK TO MAIN MENU", navigator =>
            navigator.NavigateTo(new HomeMenuScreen(_equipmentCatalog))));
        _options = options;
    }

    protected override IReadOnlyList<MenuOption> Options => _options;

    protected override string Title => "BUY - EQUIPMENT CATEGORIES";
}