using GurpsShoppingApp.Core.Contracts;
using GurpsShoppingApp.Models;

namespace GurpsShoppingApp.Screens;

public sealed class SubMenuScreen : MenuScreenBase
{
    private readonly IReadOnlyList<MenuOption> _options;
    private readonly IEquipmentCatalog? _equipmentCatalog;
    private readonly IDatabaseTableRepository? _tableRepository;

    public SubMenuScreen(
        string title,
        IEquipmentCatalog? equipmentCatalog = null,
        IDatabaseTableRepository? tableRepository = null)
    {
        Title = title;
        _equipmentCatalog = equipmentCatalog;
        _tableRepository = tableRepository;
        _options = new List<MenuOption>
        {
            new("BACK TO MAIN MENU", navigator =>
                navigator.NavigateTo(new HomeMenuScreen(_equipmentCatalog, _tableRepository)))
        };
    }

    protected override IReadOnlyList<MenuOption> Options => _options;

    protected override string Title { get; }
}
