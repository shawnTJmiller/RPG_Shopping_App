SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

CREATE TABLE [Reference].[Advantages]
(
    AdvantageID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reference_Advantages PRIMARY KEY,
    Name NVARCHAR(200) NOT NULL,
    Description NVARCHAR(MAX) NULL,
    PointCost INT NULL,
    PointCostExpression NVARCHAR(100) NULL,
    SourceBookID INT NULL,
    IsCustom BIT NOT NULL CONSTRAINT DF_Advantages_IsCustom DEFAULT (0),
    IsActive BIT NOT NULL CONSTRAINT DF_Advantages_IsActive DEFAULT (1),
    CONSTRAINT FK_Advantages_SourceBooks FOREIGN KEY (SourceBookID) REFERENCES [Reference].[SourceBooks](SourceBookID)
);
CREATE INDEX IX_Advantages_Name ON [Reference].[Advantages](Name);

CREATE TABLE [Reference].[Disadvantages]
(
    DisadvantageID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reference_Disadvantages PRIMARY KEY,
    Name NVARCHAR(200) NOT NULL,
    Description NVARCHAR(MAX) NULL,
    PointCost INT NULL,
    PointCostExpression NVARCHAR(100) NULL,
    SourceBookID INT NULL,
    IsCustom BIT NOT NULL CONSTRAINT DF_Disadvantages_IsCustom DEFAULT (0),
    IsActive BIT NOT NULL CONSTRAINT DF_Disadvantages_IsActive DEFAULT (1),
    CONSTRAINT FK_Disadvantages_SourceBooks FOREIGN KEY (SourceBookID) REFERENCES [Reference].[SourceBooks](SourceBookID)
);
CREATE INDEX IX_Disadvantages_Name ON [Reference].[Disadvantages](Name);

CREATE TABLE [Reference].[Perks]
(
    PerkID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reference_Perks PRIMARY KEY,
    Name NVARCHAR(200) NOT NULL,
    Description NVARCHAR(MAX) NULL,
    SourceBookID INT NULL,
    IsCustom BIT NOT NULL CONSTRAINT DF_Perks_IsCustom DEFAULT (0),
    IsActive BIT NOT NULL CONSTRAINT DF_Perks_IsActive DEFAULT (1),
    CONSTRAINT FK_Perks_SourceBooks FOREIGN KEY (SourceBookID) REFERENCES [Reference].[SourceBooks](SourceBookID)
);
CREATE INDEX IX_Perks_Name ON [Reference].[Perks](Name);

CREATE TABLE [Reference].[Quirks]
(
    QuirkID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reference_Quirks PRIMARY KEY,
    Name NVARCHAR(200) NOT NULL,
    Description NVARCHAR(MAX) NULL,
    SourceBookID INT NULL,
    IsCustom BIT NOT NULL CONSTRAINT DF_Quirks_IsCustom DEFAULT (0),
    IsActive BIT NOT NULL CONSTRAINT DF_Quirks_IsActive DEFAULT (1),
    CONSTRAINT FK_Quirks_SourceBooks FOREIGN KEY (SourceBookID) REFERENCES [Reference].[SourceBooks](SourceBookID)
);
CREATE INDEX IX_Quirks_Name ON [Reference].[Quirks](Name);

CREATE TABLE [Reference].[Techniques]
(
    TechniqueID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reference_Techniques PRIMARY KEY,
    Name NVARCHAR(200) NOT NULL,
    DefaultSkillID INT NULL,
    Difficulty NVARCHAR(30) NULL,
    Description NVARCHAR(MAX) NULL,
    SourceBookID INT NULL,
    IsCustom BIT NOT NULL CONSTRAINT DF_Techniques_IsCustom DEFAULT (0),
    CONSTRAINT FK_Techniques_Skills FOREIGN KEY (DefaultSkillID) REFERENCES [Reference].[Skills](SkillID),
    CONSTRAINT FK_Techniques_SourceBooks FOREIGN KEY (SourceBookID) REFERENCES [Reference].[SourceBooks](SourceBookID)
);
CREATE INDEX IX_Techniques_Name ON [Reference].[Techniques](Name);

CREATE TABLE [Reference].[Modifiers]
(
    ModifierID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reference_Modifiers PRIMARY KEY,
    Name NVARCHAR(200) NOT NULL,
    ModifierType NVARCHAR(30) NOT NULL,
    ValueExpression NVARCHAR(100) NULL,
    Description NVARCHAR(MAX) NULL,
    SourceBookID INT NULL,
    IsCustom BIT NOT NULL CONSTRAINT DF_ReferenceModifiers_IsCustom DEFAULT (0),
    CONSTRAINT CK_ReferenceModifiers_Type CHECK (ModifierType IN (N'Enhancement', N'Limitation', N'Other')),
    CONSTRAINT FK_ReferenceModifiers_SourceBooks FOREIGN KEY (SourceBookID) REFERENCES [Reference].[SourceBooks](SourceBookID)
);

CREATE TABLE [Reference].[Enhancements]
(
    EnhancementID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reference_Enhancements PRIMARY KEY,
    Name NVARCHAR(200) NOT NULL,
    ValueExpression NVARCHAR(100) NULL,
    Description NVARCHAR(MAX) NULL,
    SourceBookID INT NULL,
    IsCustom BIT NOT NULL CONSTRAINT DF_Enhancements_IsCustom DEFAULT (0),
    CONSTRAINT FK_Enhancements_SourceBooks FOREIGN KEY (SourceBookID) REFERENCES [Reference].[SourceBooks](SourceBookID)
);

CREATE TABLE [Reference].[Limitations]
(
    LimitationID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reference_Limitations PRIMARY KEY,
    Name NVARCHAR(200) NOT NULL,
    ValueExpression NVARCHAR(100) NULL,
    Description NVARCHAR(MAX) NULL,
    SourceBookID INT NULL,
    IsCustom BIT NOT NULL CONSTRAINT DF_Limitations_IsCustom DEFAULT (0),
    CONSTRAINT FK_Limitations_SourceBooks FOREIGN KEY (SourceBookID) REFERENCES [Reference].[SourceBooks](SourceBookID)
);

CREATE TABLE [Reference].[SizeModifiers]
(
    SizeModifierID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reference_SizeModifiers PRIMARY KEY,
    ModifierValue SMALLINT NOT NULL CONSTRAINT UQ_SizeModifiers_Value UNIQUE,
    Description NVARCHAR(500) NULL
);

CREATE TABLE [Equipment].[VehicleLocations]
(
    VehicleLocationID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipment_VehicleLocations PRIMARY KEY,
    ItemID INT NOT NULL,
    LocationCode NVARCHAR(100) NOT NULL,
    HitPointsExpression NVARCHAR(100) NULL,
    DamageResistanceExpression NVARCHAR(100) NULL,
    SortOrder SMALLINT NOT NULL CONSTRAINT DF_VehicleLocations_SortOrder DEFAULT (0),
    CONSTRAINT UQ_VehicleLocations_Item_Location UNIQUE (ItemID, LocationCode),
    CONSTRAINT FK_VehicleLocations_Vehicles FOREIGN KEY (ItemID) REFERENCES [Equipment].[Vehicles](ItemID)
);

CREATE TABLE [Equipment].[VehicleWeapons]
(
    VehicleWeaponID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Equipment_VehicleWeapons PRIMARY KEY,
    VehicleItemID INT NOT NULL,
    WeaponAttackModeID INT NOT NULL,
    VehicleLocationID INT NULL,
    MountDescription NVARCHAR(500) NULL,
    CONSTRAINT UQ_VehicleWeapons_Vehicle_Mode_Location UNIQUE (VehicleItemID, WeaponAttackModeID, VehicleLocationID),
    CONSTRAINT FK_VehicleWeapons_Vehicles FOREIGN KEY (VehicleItemID) REFERENCES [Equipment].[Vehicles](ItemID),
    CONSTRAINT FK_VehicleWeapons_AttackModes FOREIGN KEY (WeaponAttackModeID)
        REFERENCES [Equipment].[WeaponAttackModes](WeaponAttackModeID),
    CONSTRAINT FK_VehicleWeapons_Locations FOREIGN KEY (VehicleLocationID)
        REFERENCES [Equipment].[VehicleLocations](VehicleLocationID)
);

COMMIT TRANSACTION;