using GurpsShoppingApp.Interfaces;
using GurpsShoppingApp.Models;

namespace GurpsShoppingApp.Screens;

public sealed class UploadFileMenuScreen : MenuScreenBase
{
    private readonly Func<IMenuScreen> _backScreen;
    private readonly IReadOnlyList<MenuOption> _options;

    public UploadFileMenuScreen(Func<IMenuScreen> backScreen)
    {
        _backScreen = backScreen;
        _options = new List<MenuOption>
        {
            new("GO BACK", navigator => navigator.NavigateTo(_backScreen()))
        };
    }

    protected override IReadOnlyList<MenuOption> Options => _options;

    protected override string Title => "UPLOAD FILE";
}
