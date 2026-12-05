# Database Architecture

## Decisions

- One database per environment; functional domains are SQL schemas so cross-domain foreign keys and transactions remain within one database.
- `Equipment.Items` stores inherent item properties. Weapon, armor, vehicle, and other extension tables store category-specific properties.
- `Shopping.MerchantInventory` stores merchant quantity and sale price separately from equipment base cost. Transaction lines retain the agreed unit price as a historical snapshot.
- Per-instance changes attach to `Equipment.ItemVariants` through modifier assignment/effect tables; shared base equipment records are not updated by an instance modifier.
- `Reference` owns shared mechanical definitions. `Equipment` and `Shopping` reference those definitions rather than duplicating them.
- Monetary values and measurements use `DECIMAL`; missing values remain `NULL`; display expressions preserve variable or conditional source notation.
- SQL implementation details remain in the Data project. Core uses provider-independent interfaces and domain records.
- Migrations are append-only and SHA-256 tracked in `dbo.SchemaMigrations`. An applied migration with a changed checksum is rejected.

## Implemented Structure

```mermaid
erDiagram
    Reference_TechLevels ||--o{ Equipment_Items : classifies
    Reference_DamageTypes ||--o{ Equipment_WeaponAttackModes : describes
    Equipment_ItemCategories ||--o{ Equipment_Items : groups
    Equipment_Items ||--o| Equipment_MeleeWeapons : extends
    Equipment_Items ||--o| Equipment_RangedWeapons : extends
    Equipment_Items ||--o{ Equipment_WeaponAttackModes : supports
    Equipment_WeaponAttackModes ||--o{ Equipment_WeaponAttackModeSkills : uses
    Reference_Skills ||--o{ Equipment_WeaponAttackModeSkills : qualifies
    Shopping_Merchants ||--o{ Shopping_MerchantInventory : stocks
    Equipment_Items ||--o{ Shopping_MerchantInventory : listed_as
    Shopping_Transactions ||--o{ Shopping_TransactionItems : contains
    Equipment_Items ||--o{ Shopping_TransactionItems : sold_as
```

The migration files are the authoritative database definition. `V001` creates all six schemas and the initial Reference, Equipment, and Shopping tables. `V002` adds shared trait/technique definitions and vehicle locations/weapons. `V003` adds item variants, modifier effects, and modifier assignments. Future changes must use a new migration; never rewrite a migration already applied in an environment.

## Deferred Domains

The `Characters`, `Creatures`, and `World` schemas are created to reserve domain boundaries. Their tables are deferred because there are no character, creature, campaign, or world requirements in the current app. Character/creature template tables, campaign currencies, and cross-domain inventory ownership should be designed with those workflows rather than guessed now.

## Equipment Coverage

The model has dedicated extensions for melee/ranged weapons, grenades, explosives, ammunition, armor, shields, general equipment, tools, consumables, and vehicles. Weapon attack modes have separate skills, reaches, and damage components. Vehicles have movement modes and location-specific extensions. Original expressions and source notes are retained where a structured numeric interpretation is unavailable.

This is schema capability, not a claim that source-book coverage is complete. Review [the coverage matrix](../Database/Equipment-Data-Coverage.csv) after user-supplied or otherwise lawfully accessible source tables become available.