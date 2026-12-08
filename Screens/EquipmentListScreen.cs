using System.Data.Common;
using GurpsShoppingApp.Core.Contracts;
using GurpsShoppingApp.Core.Equipment;
using GurpsShoppingApp.Interfaces;
using GurpsShoppingApp.Models;

namespace GurpsShoppingApp.Screens;

public sealed class EquipmentListScreen : MenuScreenBase
{
    private readonly IEquipmentCatalog _equipmentCatalog;
    private readonly IDatabaseTableRepository? _tableRepository;
    private readonly EquipmentCategory _category;
    private readonly IReadOnlyList<MenuOption> _options;

    public EquipmentListScreen(
        IEquipmentCatalog equipmentCatalog,
        EquipmentCategory category,
        IDatabaseTableRepository? tableRepository = null)
    {
        _equipmentCatalog = equipmentCatalog;
        _category = category;
        _tableRepository = tableRepository;
        var options = new List<MenuOption>();

        try
        {
            var items = _equipmentCatalog.GetByCategoryAsync(category.ItemCategoryId).GetAwaiter().GetResult();
            if (items.Count == 0)
            {
                options.Add(new MenuOption("NO ITEMS IN THIS CATEGORY", _ => { }));
            }
            else
            {
                options.AddRange(items.Select(item => new MenuOption(FormatItem(item), _ => { })));
            }
        }
        catch (DbException)
        {
            options.Add(new MenuOption("CATALOG UNAVAILABLE", _ => { }));
        }

        options.Add(new MenuOption("BACK TO CATEGORIES", navigator =>
            navigator.NavigateTo(new EquipmentCategoryScreen(_equipmentCatalog, _tableRepository))));
        _options = options;
    }

    protected override IReadOnlyList<MenuOption> Options => _options;

    protected override string Title => $"BUY - {_category.Name}";

    private static string FormatItem(EquipmentItem item)
    {
        var cost = item.BaseCostExpression ?? item.BaseCost?.ToString("0.####") ?? "not listed";
        var weight = item.WeightExpression ?? item.Weight?.ToString("0.####") ?? "not listed";
        return $"{item.Name} | Cost: {cost} | Weight: {weight}";
    }
}