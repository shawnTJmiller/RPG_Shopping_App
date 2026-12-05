SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

CREATE TABLE [Equipment].[ItemVariants]
(
    ItemVariantID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipment_ItemVariants PRIMARY KEY,
    ItemID INT NOT NULL,
    VariantName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(MAX) NULL,
    IsCustom BIT NOT NULL CONSTRAINT DF_ItemVariants_IsCustom DEFAULT (0),
    IsActive BIT NOT NULL CONSTRAINT DF_ItemVariants_IsActive DEFAULT (1),
    CONSTRAINT UQ_ItemVariants_Item_Name UNIQUE (ItemID, VariantName),
    CONSTRAINT FK_ItemVariants_Items FOREIGN KEY (ItemID) REFERENCES [Equipment].[Items](ItemID)
);

CREATE TABLE [Equipment].[ModifierEffects]
(
    ModifierEffectID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipment_ModifierEffects PRIMARY KEY,
    ModifierID INT NOT NULL,
    AffectedProperty NVARCHAR(30) NOT NULL,
    Operation NVARCHAR(20) NOT NULL,
    NumericValue DECIMAL(19,4) NULL,
    ValueExpression NVARCHAR(100) NULL,
    ConditionExpression NVARCHAR(500) NULL,
    SortOrder SMALLINT NOT NULL CONSTRAINT DF_ModifierEffects_SortOrder DEFAULT (0),
    CONSTRAINT CK_ModifierEffects_Property CHECK
        (AffectedProperty IN (N'Cost', N'Weight', N'Damage', N'DamageResistance', N'Accuracy', N'Reach',
         N'MinimumStrength', N'Parry', N'Bulk', N'Recoil', N'Availability', N'LegalityClass', N'Other')),
    CONSTRAINT CK_ModifierEffects_Operation CHECK (Operation IN (N'Add', N'Multiply', N'Replace', N'Conditional')),
    CONSTRAINT CK_ModifierEffects_Value CHECK (NumericValue IS NOT NULL OR ValueExpression IS NOT NULL),
    CONSTRAINT FK_ModifierEffects_Modifiers FOREIGN KEY (ModifierID) REFERENCES [Equipment].[Modifiers](ModifierID)
);
CREATE INDEX IX_ModifierEffects_Modifier ON [Equipment].[ModifierEffects](ModifierID, SortOrder);

CREATE TABLE [Equipment].[ItemVariantModifierAssignments]
(
    ItemVariantModifierAssignmentID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipment_ItemVariantModifierAssignments PRIMARY KEY,
    ItemVariantID INT NOT NULL,
    ModifierID INT NOT NULL,
    Quantity DECIMAL(10,4) NOT NULL CONSTRAINT DF_ItemVariantModifierAssignments_Quantity DEFAULT (1),
    Notes NVARCHAR(500) NULL,
    CONSTRAINT CK_ItemVariantModifierAssignments_Quantity CHECK (Quantity > 0),
    CONSTRAINT FK_ItemVariantModifierAssignments_Variants FOREIGN KEY (ItemVariantID)
        REFERENCES [Equipment].[ItemVariants](ItemVariantID),
    CONSTRAINT FK_ItemVariantModifierAssignments_Modifiers FOREIGN KEY (ModifierID)
        REFERENCES [Equipment].[Modifiers](ModifierID)
);
CREATE INDEX IX_ItemVariantModifierAssignments_Variant ON [Equipment].[ItemVariantModifierAssignments](ItemVariantID);

CREATE TABLE [Shopping].[MerchantPriceModifierAssignments]
(
    MerchantID INT NOT NULL,
    PriceModifierID INT NOT NULL,
    SortOrder SMALLINT NOT NULL CONSTRAINT DF_MerchantPriceModifierAssignments_SortOrder DEFAULT (0),
    CONSTRAINT PK_Shopping_MerchantPriceModifierAssignments PRIMARY KEY (MerchantID, PriceModifierID),
    CONSTRAINT FK_MerchantPriceModifierAssignments_Merchants FOREIGN KEY (MerchantID)
        REFERENCES [Shopping].[Merchants](MerchantID),
    CONSTRAINT FK_MerchantPriceModifierAssignments_PriceModifiers FOREIGN KEY (PriceModifierID)
        REFERENCES [Shopping].[PriceModifiers](PriceModifierID)
);

CREATE TABLE [Shopping].[CategoryPriceModifierAssignments]
(
    ItemCategoryID INT NOT NULL,
    PriceModifierID INT NOT NULL,
    SortOrder SMALLINT NOT NULL CONSTRAINT DF_CategoryPriceModifierAssignments_SortOrder DEFAULT (0),
    CONSTRAINT PK_Shopping_CategoryPriceModifierAssignments PRIMARY KEY (ItemCategoryID, PriceModifierID),
    CONSTRAINT FK_CategoryPriceModifierAssignments_Categories FOREIGN KEY (ItemCategoryID)
        REFERENCES [Equipment].[ItemCategories](ItemCategoryID),
    CONSTRAINT FK_CategoryPriceModifierAssignments_PriceModifiers FOREIGN KEY (PriceModifierID)
        REFERENCES [Shopping].[PriceModifiers](PriceModifierID)
);

COMMIT TRANSACTION;