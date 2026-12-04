using GurpsShoppingApp.Interfaces;
using GurpsShoppingApp.Screens;

namespace GurpsShoppingApp;

public sealed class ApplicationHost : IMenuNavigator
{
    private IMenuScreen? _currentScreen;
    private bool _isRunning = true;

    public void Run()
    {
        _isRunning = true;
        NavigateTo(new HomeMenuScreen());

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
