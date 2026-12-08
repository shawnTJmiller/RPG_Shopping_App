namespace GurpsShoppingApp.Core.Database;

public sealed record DatabaseColumn(
    string Name,
    string DataType,
    bool IsNullable,
    bool IsIdentity,
    bool IsComputed,
    bool HasDefault,
    bool IsGenerated,
    bool IsHidden,
    bool IsRowVersion)
{
    public bool IsAutomaticallyGenerated =>
        IsIdentity || IsComputed || HasDefault || IsGenerated || IsHidden || IsRowVersion;
}
