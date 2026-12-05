using GurpsShoppingApp.Core.Contracts;
using GurpsShoppingApp.Models;

namespace GurpsShoppingApp.Screens;

public sealed class SubMenuScreen : MenuScreenBase
{
    private readonly IReadOnlyList<MenuOption> _options;
    private readonly IEquipmentCatalog? _equipmentCatalog;

    public SubMenuScreen(string title, IEquipmentCatalog? equipmentCatalog = null)
    {
        Title = title;
        _equipmentCatalog = equipmentCatalog;
        _options = new List<MenuOption>
        {
            new("BACK TO MAIN MENU", navigator => navigator.NavigateTo(new HomeMenuScreen(_equipmentCatalog)))
        };
    }

    protected override IReadOnlyList<MenuOption> Options => _options;

    protected override string Title { get; }
}
