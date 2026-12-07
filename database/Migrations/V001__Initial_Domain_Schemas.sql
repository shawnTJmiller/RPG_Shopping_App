SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

IF SCHEMA_ID(N'Reference') IS NULL EXEC(N'CREATE SCHEMA [Reference] AUTHORIZATION [dbo]');
IF SCHEMA_ID(N'Equipment') IS NULL EXEC(N'CREATE SCHEMA [Equipment] AUTHORIZATION [dbo]');
IF SCHEMA_ID(N'Shopping') IS NULL EXEC(N'CREATE SCHEMA [Shopping] AUTHORIZATION [dbo]');
IF SCHEMA_ID(N'Characters') IS NULL EXEC(N'CREATE SCHEMA [Characters] AUTHORIZATION [dbo]');
IF SCHEMA_ID(N'Creatures') IS NULL EXEC(N'CREATE SCHEMA [Creatures] AUTHORIZATION [dbo]');
IF SCHEMA_ID(N'World') IS NULL EXEC(N'CREATE SCHEMA [World] AUTHORIZATION [dbo]');

CREATE TABLE [Reference].[SourceBooks]
(
    SourceBookID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reference_SourceBooks PRIMARY KEY,
    Title NVARCHAR(200) NOT NULL,
    Edition NVARCHAR(50) NULL,
    SourceType NVARCHAR(30) NOT NULL,
    IsCustom BIT NOT NULL CONSTRAINT DF_SourceBooks_IsCustom DEFAULT (0),
    CONSTRAINT CK_SourceBooks_SourceType CHECK (SourceType IN (N'Official', N'Homebrew', N'Other'))
);

CREATE TABLE [Reference].[Attributes]
(
    AttributeID SMALLINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reference_Attributes PRIMARY KEY,
    Code NVARCHAR(20) NOT NULL CONSTRAINT UQ_Attributes_Code UNIQUE,
    Name NVARCHAR(100) NOT NULL
);

CREATE TABLE [Reference].[SecondaryCharacteristics]
(
    SecondaryCharacteristicID SMALLINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reference_SecondaryCharacteristics PRIMARY KEY,
    Code NVARCHAR(30) NOT NULL CONSTRAINT UQ_SecondaryCharacteristics_Code UNIQUE,
    Name NVARCHAR(100) NOT NULL
);

CREATE TABLE [Reference].[DamageTypes]
(
    DamageTypeID SMALLINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reference_DamageTypes PRIMARY KEY,
    Code NVARCHAR(30) NOT NULL CONSTRAINT UQ_DamageTypes_Code UNIQUE,
    Name NVARCHAR(100) NOT NULL,
    IsCustom BIT NOT NULL CONSTRAINT DF_DamageTypes_IsCustom DEFAULT (0)
);

CREATE TABLE [Reference].[TechLevels]
(
    TechLevelID SMALLINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reference_TechLevels PRIMARY KEY,
    Code NVARCHAR(20) NOT NULL CONSTRAINT UQ_TechLevels_Code UNIQUE,
    Name NVARCHAR(100) NOT NULL,
    Description NVARCHAR(500) NULL
);

CREATE TABLE [Reference].[SkillDifficulties]
(
    SkillDifficultyID SMALLINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reference_SkillDifficulties PRIMARY KEY,
    Code NVARCHAR(20) NOT NULL CONSTRAINT UQ_SkillDifficulties_Code UNIQUE,
    Name NVARCHAR(50) NOT NULL
);

CREATE TABLE [Reference].[Skills]
(
    SkillID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reference_Skills PRIMARY KEY,
    Name NVARCHAR(200) NOT NULL,
    SkillDifficultyID SMALLINT NULL,
    SourceBookID INT NULL,
    IsCustom BIT NOT NULL CONSTRAINT DF_Skills_IsCustom DEFAULT (0),
    CONSTRAINT FK_Skills_SkillDifficulties FOREIGN KEY (SkillDifficultyID)
        REFERENCES [Reference].[SkillDifficulties](SkillDifficultyID),
    CONSTRAINT FK_Skills_SourceBooks FOREIGN KEY (SourceBookID)
        REFERENCES [Reference].[SourceBooks](SourceBookID)
);
CREATE INDEX IX_Skills_Name ON [Reference].[Skills](Name);

CREATE TABLE [Reference].[UnitsOfMeasure]
(
    UnitOfMeasureID SMALLINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reference_UnitsOfMeasure PRIMARY KEY,
    Code NVARCHAR(30) NOT NULL CONSTRAINT UQ_UnitsOfMeasure_Code UNIQUE,
    Name NVARCHAR(100) NOT NULL,
    Dimension NVARCHAR(30) NOT NULL
);

CREATE TABLE [Equipment].[ItemCategories]
(
    ItemCategoryID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipment_ItemCategories PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL CONSTRAINT UQ_ItemCategories_Name UNIQUE,
    Description NVARCHAR(500) NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_ItemCategories_IsActive DEFAULT (1)
);

CREATE TABLE [Equipment].[ItemSubcategories]
(
    ItemSubcategoryID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipment_ItemSubcategories PRIMARY KEY,
    ItemCategoryID INT NOT NULL,
    Name NVARCHAR(100) NOT NULL,
    CONSTRAINT UQ_ItemSubcategories_Category_Name UNIQUE (ItemCategoryID, Name),
    CONSTRAINT UQ_ItemSubcategories_Category_ID UNIQUE (ItemCategoryID, ItemSubcategoryID),
    CONSTRAINT FK_ItemSubcategories_ItemCategories FOREIGN KEY (ItemCategoryID)
        REFERENCES [Equipment].[ItemCategories](ItemCategoryID)
);

CREATE TABLE [Equipment].[Items]
(
    ItemID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipment_Items PRIMARY KEY,
    ItemCategoryID INT NOT NULL,
    ItemSubcategoryID INT NULL,
    ItemName NVARCHAR(200) NOT NULL,
    Description NVARCHAR(MAX) NULL,
    TechLevelID SMALLINT NULL,
    TechLevelExpression NVARCHAR(100) NULL,
    BaseCost DECIMAL(19,4) NULL,
    BaseCostExpression NVARCHAR(100) NULL,
    Weight DECIMAL(18,4) NULL,
    WeightExpression NVARCHAR(100) NULL,
    WeightUnitID SMALLINT NULL,
    LegalityClass TINYINT NULL,
    LegalityClassExpression NVARCHAR(100) NULL,
    Notes NVARCHAR(MAX) NULL,
    IsCustom BIT NOT NULL CONSTRAINT DF_Items_IsCustom DEFAULT (0),
    IsActive BIT NOT NULL CONSTRAINT DF_Items_IsActive DEFAULT (1),
    CONSTRAINT CK_Items_BaseCost CHECK (BaseCost IS NULL OR BaseCost >= 0),
    CONSTRAINT CK_Items_Weight CHECK (Weight IS NULL OR Weight >= 0),
    CONSTRAINT FK_Items_ItemCategories FOREIGN KEY (ItemCategoryID)
        REFERENCES [Equipment].[ItemCategories](ItemCategoryID),
    CONSTRAINT FK_Items_ItemSubcategories FOREIGN KEY (ItemCategoryID, ItemSubcategoryID)
        REFERENCES [Equipment].[ItemSubcategories](ItemCategoryID, ItemSubcategoryID),
    CONSTRAINT FK_Items_TechLevels FOREIGN KEY (TechLevelID)
        REFERENCES [Reference].[TechLevels](TechLevelID),
    CONSTRAINT FK_Items_WeightUnits FOREIGN KEY (WeightUnitID)
        REFERENCES [Reference].[UnitsOfMeasure](UnitOfMeasureID)
);
CREATE INDEX IX_Items_Category_Active_Name ON [Equipment].[Items](ItemCategoryID, IsActive, ItemName);
CREATE INDEX IX_Items_TechLevel ON [Equipment].[Items](TechLevelID) WHERE TechLevelID IS NOT NULL;

CREATE TABLE [Equipment].[MeleeWeapons]
(
    ItemID INT NOT NULL CONSTRAINT PK_Equipment_MeleeWeapons PRIMARY KEY,
    MinimumStrength SMALLINT NULL,
    StrengthExpression NVARCHAR(100) NULL,
    Notes NVARCHAR(MAX) NULL,
    CONSTRAINT CK_MeleeWeapons_MinimumStrength CHECK (MinimumStrength IS NULL OR MinimumStrength >= 0),
    CONSTRAINT FK_MeleeWeapons_Items FOREIGN KEY (ItemID) REFERENCES [Equipment].[Items](ItemID)
);

CREATE TABLE [Equipment].[RangedWeapons]
(
    ItemID INT NOT NULL CONSTRAINT PK_Equipment_RangedWeapons PRIMARY KEY,
    LoadedWeight DECIMAL(18,4) NULL,
    LoadedWeightExpression NVARCHAR(100) NULL,
    ReloadTimeSeconds DECIMAL(10,2) NULL,
    ShotsExpression NVARCHAR(100) NULL,
    Notes NVARCHAR(MAX) NULL,
    CONSTRAINT CK_RangedWeapons_LoadedWeight CHECK (LoadedWeight IS NULL OR LoadedWeight >= 0),
    CONSTRAINT CK_RangedWeapons_ReloadTime CHECK (ReloadTimeSeconds IS NULL OR ReloadTimeSeconds >= 0),
    CONSTRAINT FK_RangedWeapons_Items FOREIGN KEY (ItemID) REFERENCES [Equipment].[Items](ItemID)
);

CREATE TABLE [Equipment].[WeaponAttackModes]
(
    WeaponAttackModeID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipment_WeaponAttackModes PRIMARY KEY,
    ItemID INT NOT NULL,
    AttackModeName NVARCHAR(100) NOT NULL,
    AttackType NVARCHAR(30) NOT NULL,
    DamageExpression NVARCHAR(100) NULL,
    DamageBasis NVARCHAR(20) NULL,
    DamageDiceCount SMALLINT NULL,
    DamageDiceSides SMALLINT NULL,
    DamageModifier SMALLINT NULL,
    DamageMultiplier DECIMAL(10,4) NULL,
    DamageTypeID SMALLINT NULL,
    ArmorDivisor DECIMAL(10,4) NULL,
    ReachExpression NVARCHAR(100) NULL,
    ParryModifier SMALLINT NULL,
    ParryExpression NVARCHAR(100) NULL,
    Accuracy SMALLINT NULL,
    AccuracyExpression NVARCHAR(100) NULL,
    HalfDamageRange DECIMAL(18,4) NULL,
    MaximumRange DECIMAL(18,4) NULL,
    RangeExpression NVARCHAR(100) NULL,
    RateOfFire INT NULL,
    RateOfFireExpression NVARCHAR(100) NULL,
    MinimumStrength SMALLINT NULL,
    StrengthExpression NVARCHAR(100) NULL,
    [Bulk] SMALLINT NULL,
    Recoil SMALLINT NULL,
    RequiresTwoHands BIT NULL,
    IsUnbalanced BIT NULL,
    IsFencingWeapon BIT NULL,
    CanParry BIT NULL,
    SourceStatistic NVARCHAR(200) NULL,
    Notes NVARCHAR(MAX) NULL,
    CONSTRAINT CK_WeaponAttackModes_AttackType CHECK (AttackType IN (N'Melee', N'Ranged', N'Thrown', N'Special')),
    CONSTRAINT CK_WeaponAttackModes_DamageDiceCount CHECK (DamageDiceCount IS NULL OR DamageDiceCount > 0),
    CONSTRAINT CK_WeaponAttackModes_DamageDiceSides CHECK (DamageDiceSides IS NULL OR DamageDiceSides > 0),
    CONSTRAINT CK_WeaponAttackModes_DamageMultiplier CHECK (DamageMultiplier IS NULL OR DamageMultiplier > 0),
    CONSTRAINT CK_WeaponAttackModes_ArmorDivisor CHECK (ArmorDivisor IS NULL OR ArmorDivisor > 0),
    CONSTRAINT CK_WeaponAttackModes_Ranges CHECK
        ((HalfDamageRange IS NULL OR HalfDamageRange >= 0) AND (MaximumRange IS NULL OR MaximumRange >= 0)),
    CONSTRAINT FK_WeaponAttackModes_Items FOREIGN KEY (ItemID) REFERENCES [Equipment].[Items](ItemID),
    CONSTRAINT FK_WeaponAttackModes_DamageTypes FOREIGN KEY (DamageTypeID)
        REFERENCES [Reference].[DamageTypes](DamageTypeID)
);
CREATE INDEX IX_WeaponAttackModes_Item ON [Equipment].[WeaponAttackModes](ItemID, WeaponAttackModeID);

CREATE TABLE [Equipment].[WeaponAttackModeSkills]
(
    WeaponAttackModeID INT NOT NULL,
    SkillID INT NOT NULL,
    CONSTRAINT PK_Equipment_WeaponAttackModeSkills PRIMARY KEY (WeaponAttackModeID, SkillID),
    CONSTRAINT FK_WeaponAttackModeSkills_Modes FOREIGN KEY (WeaponAttackModeID)
        REFERENCES [Equipment].[WeaponAttackModes](WeaponAttackModeID),
    CONSTRAINT FK_WeaponAttackModeSkills_Skills FOREIGN KEY (SkillID)
        REFERENCES [Reference].[Skills](SkillID)
);

CREATE TABLE [Equipment].[WeaponAttackModeReaches]
(
    WeaponAttackModeReachID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipment_WeaponAttackModeReaches PRIMARY KEY,
    WeaponAttackModeID INT NOT NULL,
    ReachValue NVARCHAR(100) NOT NULL,
    SortOrder SMALLINT NOT NULL,
    CONSTRAINT UQ_WeaponAttackModeReaches_Mode_Order UNIQUE (WeaponAttackModeID, SortOrder),
    CONSTRAINT FK_WeaponAttackModeReaches_Modes FOREIGN KEY (WeaponAttackModeID)
        REFERENCES [Equipment].[WeaponAttackModes](WeaponAttackModeID)
);

CREATE TABLE [Equipment].[WeaponAttackModeDamageComponents]
(
    DamageComponentID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipment_WeaponAttackModeDamageComponents PRIMARY KEY,
    WeaponAttackModeID INT NOT NULL,
    DamageExpression NVARCHAR(100) NOT NULL,
    DamageTypeID SMALLINT NULL,
    ArmorDivisor DECIMAL(10,4) NULL,
    SortOrder SMALLINT NOT NULL,
    Notes NVARCHAR(500) NULL,
    CONSTRAINT UQ_WeaponDamageComponents_Mode_Order UNIQUE (WeaponAttackModeID, SortOrder),
    CONSTRAINT CK_WeaponDamageComponents_ArmorDivisor CHECK (ArmorDivisor IS NULL OR ArmorDivisor > 0),
    CONSTRAINT FK_WeaponDamageComponents_Modes FOREIGN KEY (WeaponAttackModeID)
        REFERENCES [Equipment].[WeaponAttackModes](WeaponAttackModeID),
    CONSTRAINT FK_WeaponDamageComponents_DamageTypes FOREIGN KEY (DamageTypeID)
        REFERENCES [Reference].[DamageTypes](DamageTypeID)
);

CREATE TABLE [Equipment].[Grenades]
(
    ItemID INT NOT NULL CONSTRAINT PK_Equipment_Grenades PRIMARY KEY,
    FuseExpression NVARCHAR(100) NULL,
    ActivationMethod NVARCHAR(100) NULL,
    AreaOfEffectExpression NVARCHAR(100) NULL,
    EffectDescription NVARCHAR(MAX) NULL,
    CONSTRAINT FK_Grenades_Items FOREIGN KEY (ItemID) REFERENCES [Equipment].[Items](ItemID)
);

CREATE TABLE [Equipment].[Explosives]
(
    ItemID INT NOT NULL CONSTRAINT PK_Equipment_Explosives PRIMARY KEY,
    ExplosiveDamageExpression NVARCHAR(100) NULL,
    FragmentationDamageExpression NVARCHAR(100) NULL,
    FragmentationDamageTypeID SMALLINT NULL,
    BlastRadiusExpression NVARCHAR(100) NULL,
    ActivationMethod NVARCHAR(100) NULL,
    Notes NVARCHAR(MAX) NULL,
    CONSTRAINT FK_Explosives_Items FOREIGN KEY (ItemID) REFERENCES [Equipment].[Items](ItemID),
    CONSTRAINT FK_Explosives_DamageTypes FOREIGN KEY (FragmentationDamageTypeID)
        REFERENCES [Reference].[DamageTypes](DamageTypeID)
);

CREATE TABLE [Equipment].[Ammunition]
(
    ItemID INT NOT NULL CONSTRAINT PK_Equipment_Ammunition PRIMARY KEY,
    AmmunitionType NVARCHAR(100) NOT NULL,
    Caliber NVARCHAR(100) NULL,
    PackageQuantity INT NULL,
    PackageWeight DECIMAL(18,4) NULL,
    DamageModifierExpression NVARCHAR(100) NULL,
    DamageTypeOverrideID SMALLINT NULL,
    ArmorDivisorModifier DECIMAL(10,4) NULL,
    RangeModifierExpression NVARCHAR(100) NULL,
    AccuracyModifier SMALLINT NULL,
    RecoilModifier SMALLINT NULL,
    SpecialEffects NVARCHAR(MAX) NULL,
    Notes NVARCHAR(MAX) NULL,
    CONSTRAINT CK_Ammunition_PackageQuantity CHECK (PackageQuantity IS NULL OR PackageQuantity > 0),
    CONSTRAINT CK_Ammunition_PackageWeight CHECK (PackageWeight IS NULL OR PackageWeight >= 0),
    CONSTRAINT CK_Ammunition_ArmorDivisor CHECK (ArmorDivisorModifier IS NULL OR ArmorDivisorModifier > 0),
    CONSTRAINT FK_Ammunition_Items FOREIGN KEY (ItemID) REFERENCES [Equipment].[Items](ItemID),
    CONSTRAINT FK_Ammunition_DamageTypes FOREIGN KEY (DamageTypeOverrideID)
        REFERENCES [Reference].[DamageTypes](DamageTypeID)
);

CREATE TABLE [Equipment].[WeaponAmmunitionCompatibility]
(
    ItemID INT NOT NULL,
    AmmunitionItemID INT NOT NULL,
    Notes NVARCHAR(500) NULL,
    CONSTRAINT PK_Equipment_WeaponAmmunitionCompatibility PRIMARY KEY (ItemID, AmmunitionItemID),
    CONSTRAINT FK_WeaponAmmunition_Weapons FOREIGN KEY (ItemID) REFERENCES [Equipment].[RangedWeapons](ItemID),
    CONSTRAINT FK_WeaponAmmunition_Ammunition FOREIGN KEY (AmmunitionItemID)
        REFERENCES [Equipment].[Ammunition](ItemID)
);

CREATE TABLE [Equipment].[Armor]
(
    ItemID INT NOT NULL CONSTRAINT PK_Equipment_Armor PRIMARY KEY,
    IsFlexible BIT NULL,
    MinimumStrength SMALLINT NULL,
    ConcealabilityExpression NVARCHAR(100) NULL,
    Notes NVARCHAR(MAX) NULL,
    CONSTRAINT CK_Armor_MinimumStrength CHECK (MinimumStrength IS NULL OR MinimumStrength >= 0),
    CONSTRAINT FK_Armor_Items FOREIGN KEY (ItemID) REFERENCES [Equipment].[Items](ItemID)
);

CREATE TABLE [Equipment].[ArmorCoverage]
(
    ArmorCoverageID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipment_ArmorCoverage PRIMARY KEY,
    ItemID INT NOT NULL,
    HitLocation NVARCHAR(100) NOT NULL,
    DamageResistanceExpression NVARCHAR(100) NOT NULL,
    DamageTypeID SMALLINT NULL,
    IsFlexible BIT NULL,
    Notes NVARCHAR(500) NULL,
    CONSTRAINT UQ_ArmorCoverage_Item_Location_Type UNIQUE (ItemID, HitLocation, DamageTypeID),
    CONSTRAINT FK_ArmorCoverage_Armor FOREIGN KEY (ItemID) REFERENCES [Equipment].[Armor](ItemID),
    CONSTRAINT FK_ArmorCoverage_DamageTypes FOREIGN KEY (DamageTypeID)
        REFERENCES [Reference].[DamageTypes](DamageTypeID)
);

CREATE TABLE [Equipment].[Shields]
(
    ItemID INT NOT NULL CONSTRAINT PK_Equipment_Shields PRIMARY KEY,
    DefenseBonusExpression NVARCHAR(100) NULL,
    DamageResistanceExpression NVARCHAR(100) NULL,
    HitPointsExpression NVARCHAR(100) NULL,
    MinimumStrength SMALLINT NULL,
    CoverageExpression NVARCHAR(200) NULL,
    Notes NVARCHAR(MAX) NULL,
    CONSTRAINT FK_Shields_Items FOREIGN KEY (ItemID) REFERENCES [Equipment].[Items](ItemID)
);

CREATE TABLE [Equipment].[GeneralEquipment]
(
    ItemID INT NOT NULL CONSTRAINT PK_Equipment_GeneralEquipment PRIMARY KEY,
    Capacity DECIMAL(18,4) NULL,
    CapacityUnitID SMALLINT NULL,
    Dimensions NVARCHAR(200) NULL,
    OperatingDurationExpression NVARCHAR(100) NULL,
    PowerRequirements NVARCHAR(200) NULL,
    UsesCount INT NULL,
    IsReusable BIT NULL,
    Effects NVARCHAR(MAX) NULL,
    CONSTRAINT CK_GeneralEquipment_Capacity CHECK (Capacity IS NULL OR Capacity >= 0),
    CONSTRAINT CK_GeneralEquipment_Uses CHECK (UsesCount IS NULL OR UsesCount >= 0),
    CONSTRAINT FK_GeneralEquipment_Items FOREIGN KEY (ItemID) REFERENCES [Equipment].[Items](ItemID),
    CONSTRAINT FK_GeneralEquipment_Units FOREIGN KEY (CapacityUnitID)
        REFERENCES [Reference].[UnitsOfMeasure](UnitOfMeasureID)
);

CREATE TABLE [Equipment].[Tools]
(
    ItemID INT NOT NULL CONSTRAINT PK_Equipment_Tools PRIMARY KEY,
    EquipmentQuality NVARCHAR(50) NULL,
    AssociatedSkillID INT NULL,
    SkillModifier SMALLINT NULL,
    MaintenanceRequirements NVARCHAR(MAX) NULL,
    CONSTRAINT FK_Tools_Items FOREIGN KEY (ItemID) REFERENCES [Equipment].[Items](ItemID),
    CONSTRAINT FK_Tools_Skills FOREIGN KEY (AssociatedSkillID) REFERENCES [Reference].[Skills](SkillID)
);

CREATE TABLE [Equipment].[Consumables]
(
    ItemID INT NOT NULL CONSTRAINT PK_Equipment_Consumables PRIMARY KEY,
    NumberOfUses DECIMAL(18,4) NULL,
    ConsumptionPerUse DECIMAL(18,4) NULL,
    Effects NVARCHAR(MAX) NULL,
    CONSTRAINT CK_Consumables_NumberOfUses CHECK (NumberOfUses IS NULL OR NumberOfUses >= 0),
    CONSTRAINT CK_Consumables_Consumption CHECK (ConsumptionPerUse IS NULL OR ConsumptionPerUse >= 0),
    CONSTRAINT FK_Consumables_Items FOREIGN KEY (ItemID) REFERENCES [Equipment].[Items](ItemID)
);

CREATE TABLE [Equipment].[Vehicles]
(
    ItemID INT NOT NULL CONSTRAINT PK_Equipment_Vehicles PRIMARY KEY,
    VehicleType NVARCHAR(100) NULL,
    OperatingSkillID INT NULL,
    Strength INT NULL,
    HitPoints INT NULL,
    Handling SMALLINT NULL,
    StabilityRating SMALLINT NULL,
    Health SMALLINT NULL,
    HealthExpression NVARCHAR(100) NULL,
    LoadedWeight DECIMAL(18,4) NULL,
    LoadCapacity DECIMAL(18,4) NULL,
    WeightUnitID SMALLINT NULL,
    SizeModifier SMALLINT NULL,
    CrewCapacity INT NULL,
    PassengerCapacity INT NULL,
    OccupancyExpression NVARCHAR(100) NULL,
    DamageResistanceExpression NVARCHAR(100) NULL,
    OperationalRange DECIMAL(18,4) NULL,
    RangeUnitID SMALLINT NULL,
    RangeExpression NVARCHAR(100) NULL,
    Draft DECIMAL(18,4) NULL,
    DraftUnitID SMALLINT NULL,
    Notes NVARCHAR(MAX) NULL,
    CONSTRAINT CK_Vehicles_Nonnegative CHECK
        ((Strength IS NULL OR Strength >= 0) AND (HitPoints IS NULL OR HitPoints >= 0)
         AND (LoadedWeight IS NULL OR LoadedWeight >= 0) AND (LoadCapacity IS NULL OR LoadCapacity >= 0)
         AND (CrewCapacity IS NULL OR CrewCapacity >= 0) AND (PassengerCapacity IS NULL OR PassengerCapacity >= 0)
         AND (OperationalRange IS NULL OR OperationalRange >= 0) AND (Draft IS NULL OR Draft >= 0)),
    CONSTRAINT FK_Vehicles_Items FOREIGN KEY (ItemID) REFERENCES [Equipment].[Items](ItemID),
    CONSTRAINT FK_Vehicles_Skills FOREIGN KEY (OperatingSkillID) REFERENCES [Reference].[Skills](SkillID),
    CONSTRAINT FK_Vehicles_WeightUnits FOREIGN KEY (WeightUnitID)
        REFERENCES [Reference].[UnitsOfMeasure](UnitOfMeasureID),
    CONSTRAINT FK_Vehicles_RangeUnits FOREIGN KEY (RangeUnitID)
        REFERENCES [Reference].[UnitsOfMeasure](UnitOfMeasureID),
    CONSTRAINT FK_Vehicles_DraftUnits FOREIGN KEY (DraftUnitID)
        REFERENCES [Reference].[UnitsOfMeasure](UnitOfMeasureID)
);

CREATE TABLE [Equipment].[VehicleMovementModes]
(
    VehicleMovementModeID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipment_VehicleMovementModes PRIMARY KEY,
    ItemID INT NOT NULL,
    ModeName NVARCHAR(50) NOT NULL,
    AccelerationExpression NVARCHAR(100) NULL,
    TopSpeedExpression NVARCHAR(100) NULL,
    StallSpeedExpression NVARCHAR(100) NULL,
    MovementUnitID SMALLINT NULL,
    SortOrder SMALLINT NOT NULL CONSTRAINT DF_VehicleMovementModes_SortOrder DEFAULT (0),
    CONSTRAINT UQ_VehicleMovementModes_Item_Name UNIQUE (ItemID, ModeName),
    CONSTRAINT FK_VehicleMovementModes_Vehicles FOREIGN KEY (ItemID) REFERENCES [Equipment].[Vehicles](ItemID),
    CONSTRAINT FK_VehicleMovementModes_Units FOREIGN KEY (MovementUnitID)
        REFERENCES [Reference].[UnitsOfMeasure](UnitOfMeasureID)
);

CREATE TABLE [Equipment].[Modifiers]
(
    ModifierID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipment_Modifiers PRIMARY KEY,
    Name NVARCHAR(150) NOT NULL,
    ModifierType NVARCHAR(30) NOT NULL,
    CostOperation NVARCHAR(20) NULL,
    CostValue DECIMAL(19,4) NULL,
    WeightOperation NVARCHAR(20) NULL,
    WeightValue DECIMAL(18,4) NULL,
    Description NVARCHAR(MAX) NULL,
    IsCustom BIT NOT NULL CONSTRAINT DF_EquipmentModifiers_IsCustom DEFAULT (0),
    CONSTRAINT CK_EquipmentModifiers_Type CHECK (ModifierType IN (N'Modifier', N'Enchantment', N'Quality', N'Custom')),
    CONSTRAINT CK_EquipmentModifiers_CostOperation CHECK (CostOperation IS NULL OR CostOperation IN (N'Add', N'Multiply', N'Replace')),
    CONSTRAINT CK_EquipmentModifiers_WeightOperation CHECK (WeightOperation IS NULL OR WeightOperation IN (N'Add', N'Multiply', N'Replace'))
);

CREATE TABLE [Equipment].[ItemModifierAssignments]
(
    ItemModifierAssignmentID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipment_ItemModifierAssignments PRIMARY KEY,
    ItemID INT NOT NULL,
    ModifierID INT NOT NULL,
    Quantity DECIMAL(10,4) NOT NULL CONSTRAINT DF_ItemModifierAssignments_Quantity DEFAULT (1),
    Notes NVARCHAR(500) NULL,
    CONSTRAINT CK_ItemModifierAssignments_Quantity CHECK (Quantity > 0),
    CONSTRAINT FK_ItemModifierAssignments_Items FOREIGN KEY (ItemID) REFERENCES [Equipment].[Items](ItemID),
    CONSTRAINT FK_ItemModifierAssignments_Modifiers FOREIGN KEY (ModifierID) REFERENCES [Equipment].[Modifiers](ModifierID)
);
CREATE INDEX IX_ItemModifierAssignments_Item ON [Equipment].[ItemModifierAssignments](ItemID);

CREATE TABLE [Equipment].[ItemSourceReferences]
(
    ItemSourceReferenceID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipment_ItemSourceReferences PRIMARY KEY,
    ItemID INT NOT NULL,
    SourceBookID INT NOT NULL,
    PageNumber NVARCHAR(30) NULL,
    TableName NVARCHAR(150) NULL,
    EntryIdentifier NVARCHAR(150) NULL,
    FootnoteIdentifier NVARCHAR(50) NULL,
    SpecialRules NVARCHAR(MAX) NULL,
    CONSTRAINT FK_ItemSourceReferences_Items FOREIGN KEY (ItemID) REFERENCES [Equipment].[Items](ItemID),
    CONSTRAINT FK_ItemSourceReferences_SourceBooks FOREIGN KEY (SourceBookID)
        REFERENCES [Reference].[SourceBooks](SourceBookID)
);
CREATE INDEX IX_ItemSourceReferences_Item ON [Equipment].[ItemSourceReferences](ItemID);

CREATE TABLE [Shopping].[MerchantTypes]
(
    MerchantTypeID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Shopping_MerchantTypes PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL CONSTRAINT UQ_MerchantTypes_Name UNIQUE,
    Description NVARCHAR(500) NULL
);

CREATE TABLE [Shopping].[Merchants]
(
    MerchantID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Shopping_Merchants PRIMARY KEY,
    MerchantTypeID INT NULL,
    Name NVARCHAR(200) NOT NULL,
    Description NVARCHAR(MAX) NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_Merchants_IsActive DEFAULT (1),
    CONSTRAINT FK_Merchants_MerchantTypes FOREIGN KEY (MerchantTypeID)
        REFERENCES [Shopping].[MerchantTypes](MerchantTypeID)
);
CREATE INDEX IX_Merchants_Name_Active ON [Shopping].[Merchants](Name, IsActive);

CREATE TABLE [Shopping].[MerchantInventory]
(
    MerchantInventoryID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Shopping_MerchantInventory PRIMARY KEY,
    MerchantID INT NOT NULL,
    ItemID INT NOT NULL,
    Quantity INT NOT NULL,
    SalePrice DECIMAL(19,4) NOT NULL,
    IsAvailable BIT NOT NULL CONSTRAINT DF_MerchantInventory_IsAvailable DEFAULT (1),
    UpdatedAtUtc DATETIME2(0) NOT NULL CONSTRAINT DF_MerchantInventory_UpdatedAtUtc DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT UQ_MerchantInventory_Merchant_Item UNIQUE (MerchantID, ItemID),
    CONSTRAINT CK_MerchantInventory_Quantity CHECK (Quantity >= 0),
    CONSTRAINT CK_MerchantInventory_SalePrice CHECK (SalePrice >= 0),
    CONSTRAINT FK_MerchantInventory_Merchants FOREIGN KEY (MerchantID) REFERENCES [Shopping].[Merchants](MerchantID),
    CONSTRAINT FK_MerchantInventory_Items FOREIGN KEY (ItemID) REFERENCES [Equipment].[Items](ItemID)
);
CREATE INDEX IX_MerchantInventory_Item ON [Shopping].[MerchantInventory](ItemID, MerchantID);

CREATE TABLE [Shopping].[ShopTypes]
(
    ShopTypeID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Shopping_ShopTypes PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL CONSTRAINT UQ_ShopTypes_Name UNIQUE,
    Description NVARCHAR(500) NULL
);

CREATE TABLE [Shopping].[ShopTypeItemCategories]
(
    ShopTypeID INT NOT NULL,
    ItemCategoryID INT NOT NULL,
    CONSTRAINT PK_Shopping_ShopTypeItemCategories PRIMARY KEY (ShopTypeID, ItemCategoryID),
    CONSTRAINT FK_ShopTypeItemCategories_ShopTypes FOREIGN KEY (ShopTypeID) REFERENCES [Shopping].[ShopTypes](ShopTypeID),
    CONSTRAINT FK_ShopTypeItemCategories_Categories FOREIGN KEY (ItemCategoryID)
        REFERENCES [Equipment].[ItemCategories](ItemCategoryID)
);

CREATE TABLE [Shopping].[PriceModifiers]
(
    PriceModifierID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Shopping_PriceModifiers PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL,
    Operation NVARCHAR(20) NOT NULL,
    Value DECIMAL(19,4) NOT NULL,
    CONSTRAINT CK_PriceModifiers_Operation CHECK (Operation IN (N'Add', N'Multiply', N'Replace'))
);

CREATE TABLE [Shopping].[AvailabilityRules]
(
    AvailabilityRuleID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Shopping_AvailabilityRules PRIMARY KEY,
    MerchantID INT NULL,
    ItemCategoryID INT NULL,
    MinimumTechLevelID SMALLINT NULL,
    MaximumLegalityClass TINYINT NULL,
    IsAvailable BIT NOT NULL,
    RuleExpression NVARCHAR(500) NULL,
    CONSTRAINT FK_AvailabilityRules_Merchants FOREIGN KEY (MerchantID) REFERENCES [Shopping].[Merchants](MerchantID),
    CONSTRAINT FK_AvailabilityRules_Categories FOREIGN KEY (ItemCategoryID)
        REFERENCES [Equipment].[ItemCategories](ItemCategoryID),
    CONSTRAINT FK_AvailabilityRules_TechLevels FOREIGN KEY (MinimumTechLevelID)
        REFERENCES [Reference].[TechLevels](TechLevelID)
);

CREATE TABLE [Shopping].[Transactions]
(
    TransactionID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Shopping_Transactions PRIMARY KEY,
    MerchantID INT NULL,
    TransactionType NVARCHAR(20) NOT NULL,
    TransactionStatus NVARCHAR(20) NOT NULL,
    CurrencyCode NVARCHAR(10) NULL,
    CreatedAtUtc DATETIME2(0) NOT NULL CONSTRAINT DF_Transactions_CreatedAtUtc DEFAULT (SYSUTCDATETIME()),
    Notes NVARCHAR(1000) NULL,
    CONSTRAINT CK_Transactions_Type CHECK (TransactionType IN (N'Purchase', N'Sale', N'Trade')),
    CONSTRAINT CK_Transactions_Status CHECK (TransactionStatus IN (N'Pending', N'Completed', N'Cancelled')),
    CONSTRAINT FK_Transactions_Merchants FOREIGN KEY (MerchantID) REFERENCES [Shopping].[Merchants](MerchantID)
);

CREATE TABLE [Shopping].[TransactionItems]
(
    TransactionItemID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Shopping_TransactionItems PRIMARY KEY,
    TransactionID BIGINT NOT NULL,
    ItemID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(19,4) NOT NULL,
    LineTotal AS (CONVERT(DECIMAL(28,4), Quantity) * UnitPrice) PERSISTED,
    CONSTRAINT CK_TransactionItems_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_TransactionItems_UnitPrice CHECK (UnitPrice >= 0),
    CONSTRAINT FK_TransactionItems_Transactions FOREIGN KEY (TransactionID)
        REFERENCES [Shopping].[Transactions](TransactionID),
    CONSTRAINT FK_TransactionItems_Items FOREIGN KEY (ItemID) REFERENCES [Equipment].[Items](ItemID)
);
CREATE INDEX IX_TransactionItems_Transaction ON [Shopping].[TransactionItems](TransactionID);

COMMIT TRANSACTION;