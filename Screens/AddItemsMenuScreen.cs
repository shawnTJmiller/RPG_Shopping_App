using GurpsShoppingApp.Core.Contracts;
using GurpsShoppingApp.Interfaces;
using GurpsShoppingApp.Models;

namespace GurpsShoppingApp.Screens;

public sealed class AddItemsMenuScreen : MenuScreenBase
{
    private readonly IEquipmentCatalog? _equipmentCatalog;
    private readonly IDatabaseTableRepository? _tableRepository;
    private readonly IReadOnlyList<MenuOption> _options;

    public AddItemsMenuScreen(
        IEquipmentCatalog? equipmentCatalog,
        IDatabaseTableRepository? tableRepository)
    {
        _equipmentCatalog = equipmentCatalog;
        _tableRepository = tableRepository;
        _options = new List<MenuOption>
        {
            new("SELECT TABLE", navigator => navigator.NavigateTo(CreateSchemaScreen())),
            new("UPLOAD FILE", navigator => navigator.NavigateTo(new UploadFileMenuScreen(CreateSelf))),
            new("RETURN TO PREVIOUS MENU", navigator =>
                navigator.NavigateTo(new HomeMenuScreen(_equipmentCatalog, _tableRepository)))
        };
    }

    protected override IReadOnlyList<MenuOption> Options => _options;

    protected override string Title => "ADD ITEMS TO DB TABLE";

    private IMenuScreen CreateSchemaScreen()
    {
        return _tableRepository is null
            ? new DatabaseNoticeScreen("Database is not configured.", CreateSelf)
            : DatabaseSchemaScreen.Load(_tableRepository, CreateSelf);
    }

    private IMenuScreen CreateSelf()
    {
        return new AddItemsMenuScreen(_equipmentCatalog, _tableRepository);
    }
}
