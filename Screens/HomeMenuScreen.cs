using GurpsShoppingApp.Interfaces;
using GurpsShoppingApp.Models;
using GurpsShoppingApp.Core.Contracts;

namespace GurpsShoppingApp.Screens;

public sealed class HomeMenuScreen : MenuScreenBase
{
    private readonly IReadOnlyList<MenuOption> _options;

    public HomeMenuScreen(
        IEquipmentCatalog? equipmentCatalog = null,
        IDatabaseTableRepository? tableRepository = null)
    {
        _options = new List<MenuOption>
        {
            new("BUY", navigator => navigator.NavigateTo(equipmentCatalog is null
                ? new SubMenuScreen("BUY MENU", equipmentCatalog, tableRepository)
                : new EquipmentCategoryScreen(equipmentCatalog, tableRepository))),
            new("SELL", navigator => navigator.NavigateTo(
                new SubMenuScreen("SELL MENU", equipmentCatalog, tableRepository))),
            new("TRADE", navigator => navigator.NavigateTo(
                new SubMenuScreen("TRADE MENU", equipmentCatalog, tableRepository))),
            new("ADD ITEMS TO LIST", navigator => navigator.NavigateTo(
                new AddItemsMenuScreen(equipmentCatalog, tableRepository))),
            new("CLOSE APP", navigator => navigator.Exit())
        };
    }

    protected override IReadOnlyList<MenuOption> Options => _options;

    protected override string Title => "HOME MENU";
}
