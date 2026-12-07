namespace GurpsShoppingApp.Core.Equipment;

public sealed record EquipmentItem(
    int ItemId,
    string Name,
    int CategoryId,
    decimal? BaseCost,
    string? BaseCostExpression,
    decimal? Weight,
    string? WeightExpression,
    int? TechLevelId,
    byte? LegalityClass,
    bool IsCustom);