using GurpsShoppingApp.Models;

namespace GurpsShoppingApp.Screens;

public sealed class SubMenuScreen : MenuScreenBase
{
    private readonly List<MenuOption> _options = new()
    {
        new("BACK TO MAIN MENU", navigator => navigator.NavigateTo(new HomeMenuScreen()))
    };

    public SubMenuScreen(string title)
    {
        Title = title;
    }

    protected override IReadOnlyList<MenuOption> Options => _options;

    protected override string Title { get; }
}
