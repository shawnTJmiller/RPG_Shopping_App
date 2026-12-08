using GurpsShoppingApp.Interfaces;
using GurpsShoppingApp.Models;

namespace GurpsShoppingApp.Screens;

public sealed class DatabaseNoticeScreen : MenuScreenBase
{
    private readonly string _message;
    private readonly Func<IMenuScreen> _backScreen;
    private readonly IReadOnlyList<MenuOption> _options;

    public DatabaseNoticeScreen(string message, Func<IMenuScreen> backScreen)
    {
        _message = message;
        _backScreen = backScreen;
        _options = new List<MenuOption>
        {
            new("GO BACK", navigator => navigator.NavigateTo(_backScreen()))
        };
    }

    protected override IReadOnlyList<MenuOption> Options => _options;

    protected override string Title => _message;
}
