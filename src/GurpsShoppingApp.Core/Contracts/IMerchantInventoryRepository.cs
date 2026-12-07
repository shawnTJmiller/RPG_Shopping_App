using GurpsShoppingApp.Core.Shopping;

namespace GurpsShoppingApp.Core.Contracts;

public interface IMerchantInventoryRepository
{
    Task<IReadOnlyList<MerchantInventoryItem>> GetInventoryAsync(
        int merchantId,
        CancellationToken cancellationToken = default);
}