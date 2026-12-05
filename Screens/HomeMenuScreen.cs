using GurpsShoppingApp.Interfaces;
using GurpsShoppingApp.Models;
using GurpsShoppingApp.Core.Contracts;

namespace GurpsShoppingApp.Screens;

public sealed class HomeMenuScreen : MenuScreenBase
{
    private readonly IReadOnlyList<MenuOption> _options;

    public HomeMenuScreen(IEquipmentCatalog? equipmentCatalog = null)
    {
        _options = new List<MenuOption>
        {
            new("BUY", navigator => navigator.NavigateTo(equipmentCatalog is null
                ? new SubMenuScreen("BUY MENU")
                : new EquipmentCategoryScreen(equipmentCatalog))),
            new("SELL", navigator => navigator.NavigateTo(new SubMenuScreen("SELL MENU", equipmentCatalog))),
            new("TRADE", navigator => navigator.NavigateTo(new SubMenuScreen("TRADE MENU", equipmentCatalog))),
            new("ADD ITEMS TO LIST", navigator => navigator.NavigateTo(new SubMenuScreen("ADD ITEMS TO LIST MENU", equipmentCatalog))),
            new("CLOSE APP", navigator => navigator.Exit())
        };
    }

    protected override IReadOnlyList<MenuOption> Options => _options;

    protected override string Title => "HOME MENU";
}
