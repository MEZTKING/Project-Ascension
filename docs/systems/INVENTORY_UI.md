# The Archive

B or Inventory opens the shared client menu. B closes it outside text entry. The close button works during search. Combat shortcuts are suppressed while browsing. Compact windows use horizontal scrolling for navigation and filters.

Inventory and Collection request a read-only snapshot on entry. The server clones stacks, discovery flags and mastery/evolution records for the caller. Gold uses a replicated attribute. Item data refreshes on re-entry. Reads are limited to one per second. The client spaces requests and retries transient failures up to three total attempts, ignoring superseded responses.

Inventory distinguishes unconsumed quantities from permanent power mastery. Collection tracks historical item discovery, including consumed items. Equipment manages rolled records separately. Weapons filters swords. Accessories and consumables appear under All. Filters and search persist across pages. Display rarity labels have no effect on combat.

Archive.luau owns navigation and native components. InventoryController renders cards, BuildController owns Stats and Powers, and EquipmentController sends existing revision-checked requests. The grid rebuilds on search and is suitable only for the current small catalog.
