using GurpsShoppingApp.Core.Equipment;

namespace GurpsShoppingApp.Core.Contracts;

public interface IEquipmentCatalog
{
    Task<IReadOnlyList<EquipmentCategory>> GetCategoriesAsync(
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<EquipmentItem>> GetByCategoryAsync(
        int categoryId,
        CancellationToken cancellationToken = default);
}