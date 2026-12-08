using GurpsShoppingApp.Interfaces;
using GurpsShoppingApp.Screens;
using GurpsShoppingApp.Core.Contracts;

namespace GurpsShoppingApp;

public sealed class ApplicationHost : IMenuNavigator
{
    private readonly IEquipmentCatalog? _equipmentCatalog;
    private readonly IDatabaseTableRepository? _tableRepository;
    private IMenuScreen? _currentScreen;
    private bool _isRunning = true;

    public ApplicationHost(
        IEquipmentCatalog? equipmentCatalog = null,
        IDatabaseTableRepository? tableRepository = null)
    {
        _equipmentCatalog = equipmentCatalog;
        _tableRepository = tableRepository;
    }

    public void Run()
    {
        _isRunning = true;
        NavigateTo(new HomeMenuScreen(_equipmentCatalog, _tableRepository));

        while (_isRunning && _currentScreen is not null)
        {
            _currentScreen.Show(this);
        }
    }

    public void NavigateTo(IMenuScreen screen)
    {
        _currentScreen = screen;
    }

    public void Exit()
    {
        _isRunning = false;
    }
}
