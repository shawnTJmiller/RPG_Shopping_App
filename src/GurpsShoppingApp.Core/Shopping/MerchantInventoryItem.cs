using GurpsShoppingApp.Core.Equipment;

namespace GurpsShoppingApp.Core.Shopping;

public sealed record MerchantInventoryItem(
    int MerchantInventoryId,
    int MerchantId,
    EquipmentItem Item,
    int Quantity,
    decimal SalePrice);