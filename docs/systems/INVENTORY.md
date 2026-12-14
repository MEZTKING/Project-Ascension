# Inventory foundation — v0.1.0 draft
Implemented: stable item IDs, ten seed definitions, integer quantities, per-item stack limits, 5000 distinct-ID ceiling, collection history, defensive snapshots, server-only add/remove and trade eligibility. Base power consumption creates a separate ownership record; duplicate unlocks do not consume items. Special/fused powers cannot enter through this path.
Limits are provisional; 5000 distinct IDs is not a verified DataStore capacity. Unique equipment rolls are not implemented; future randomized equipment needs instance IDs rather than shared stacks. No client mutation remotes, trade execution, persistence or UI yet. All callers must supply a server-owned profile. Operations do not yield.
Manual test: run InventorySpec in Studio server command bar. Test status: authored, not executed.
Next: session-safe profile persistence, lifecycle and migrations, read-only inventory UI, integration tests.
