# Market Ledger 0.9.3

A WoW Forever addon for Auction House prices, crafting margins, and recipe tracking across professions.

## Install

From the project directory, run `.\Update-MarketLedger.ps1`. It locates WoW Forever and installs the addon to `_forever_/Interface/AddOns/MarketLedger/MarketLedger.toc`. You can pass `-GameFolder` to specify another Forever installation.

Start WoW and look for the gold coin next to **Market Ledger** in the character screen's AddOns list. The updater copies the addon files and this README into the installed addon folder. Your saved prices, recipe status, settings, and queues live in WoW's SavedVariables folder.

## Watch the market

Hover over tabs and buttons such as **Watchlist**, **Craft profit**, and **Scan list** to see what they do.
Hover over the sort button for definitions of **Price**, **Revenue**, **Batch profit**, and **Unit profit**. **Profit help** below the Craft Profit results shows how each is calculated.
**Lowest** shows the lowest scanned Auction House buyout per item. The **Price scan age** legend is at the bottom of both Watchlist and Craft Profit. Prices are green through 15 minutes, yellow through 1 hour, orange through 3 hours, and red after 3 hours. Gray means there is no scan. Hover over any item or reagent for its scan time, age, cheapest buyout, and available units. In Craft Profit, select a reagent to keep its scan details visible. The reagent list shows the last scanned unit price and estimated batch cost when the scan found enough listings.

The same age colors apply to **Price**, **Revenue**, **Batch profit**, and **Unit profit** in Craft Profit and Learned items. Profit uses the oldest scan among the finished item and its ingredients. Hover over a profit row for that timestamp.
Use the mouse wheel over the item or recipe list, or drag the scrollbar next to the prices. **Prev** and **Next** jump a full page.

1. Click the gold coin on the minimap or type `/marketledger`. Right-click the minimap button to pick an icon, or drag it around the minimap with the left mouse button to save a new position. At the Auction House you can also click **Market Ledger** beside the auction window.
2. Scan at your faction's Auction House. Market Ledger stores scans under your faction and uses the 5% faction sale cut for profit estimates.
3. Use **Plants**, **Fishing**, **Alchemy**, **Cooking**, and **All items** at the top of Watchlist. Alchemy and Cooking include finished items from the bundled recipe catalog and have narrower filters for flasks, meals, and more. **Scan all** refreshes tracked items, including pins. **Scan list** refreshes the current category, subtype, and search results. **Scan item** refreshes just the selected item.
4. Select an item in Watchlist or a recipe in Craft Profit to see the same item price history panel, including in Favorites. For recipes the chart shows the finished item's price. Click **30 days** to switch between 30 and 90 days. The horizontal axis uses UTC dates. Hover over a point for its date and unit buyout. Each point uses the latest scan with a buyout on that UTC day. Prices are saved locally by market and there is no historical backfill.
   The top-right timestamp is the most recent check for any tracked item in your market. The selected item's quote shows its own scan time and age.
5. A plant's **Farm** line appears directly under its name and stays visible while the scan queue is open. **Used in recipes** shows the finished items and their latest unit buyouts from the bundled relationships and your saved recipes. Click a finished item to open its price history, or use **Scan uses** to refresh those outputs together. **Back to selection** returns to the ingredient you were viewing.
6. The default **Requirement** sort shows highest Herbalism skill for plants and highest required character level for other items. **All items** groups plants before other items in this sort. Use the sort menu to order by lowest price, average price, available units, or revenue in either direction. Revenue is the estimated sale price after the 5% cut.
7. Hover over an item row, the selected item's name or icon, or a finished item under **Used in recipes** to see WoW's item tooltip. Use **Link to chat** on the selected item or Shift-click an item to insert its clickable link in the chat input. Press Enter when you're ready to share it.

## Quick prices and listing quantities

- At the Auction House, click **Quick prices** to refresh the lowest buyouts and total listed quantities for the current Watchlist or Favorites, including later pages. The button respects the current filters. Quick quotes update price history. The chart always shows the lowest buyout.
- **Lowest**, **Avg each**, and **Units** are visible together in Watchlist and Favorites. **Avg each** uses the cheapest detailed listings for the chosen quantity, and shows a dash if there is insufficient detail. A plus after the units means the scan saw at least that many. Detailed Watchlist scans and their queue actions use the chosen quantity.
- Enter a quantity beside **Min units** and press Enter to turn on the filter. It shows items whose latest scan saw at least that many units. Click **Min units: On** to turn the filter off and keep the average column for that quantity. Market Ledger remembers the quantity between sessions.
- An arrow by **Lowest** compares the latest price with the most recent scan at or before 24 hours ago, up to 48 hours old. An unchanged price or missing comparison leaves the arrow blank. Hover over a row to see the comparison price and timestamp. The rolling comparison stores at most one observation per hour for roughly two days per item, separately from the daily chart.
- Quick quantities can include your own listings. Detailed scans exclude your listings and store the quantities available at each price. Craft Profit uses its own detailed scan timestamps and costs, including when a quick quote is newer.

## Track favorite items

Click the star by any item, recipe, or reagent to toggle its favorite status. A gold star marks a favorite. The **Favorites** button stays beside **Watchlist** and **Craft profit**. From Watchlist, click **Favorites** and select an item to see its saved price chart. Click **Scan list** at the Auction House to refresh the shortlist, or use **Queue current list** to scan it later.

Click **Favorites: On** to return to the previous list in either view. To take an item off the shortlist, click **Unfavorite**, its star, or **Remove favorite** in the Watchlist favorites. Click **Removed favorites** in the header to find and restore it by name. The catalog and price history stay available. Items hidden by older versions are visible again and listed under **Removed favorites** unless already favorited.

Open **Craft Profit → Favorites** to compare recipes that make your favorite items. It starts with all professions and sorts by highest **Unit profit**. **Scan list** refreshes the matching recipe outputs and ingredients at the Auction House. Recipes that make the same item share its star and each appear separately. Recipes without a separate item, such as direct enchants, have their own star and their scans cover the ingredients.

## Queue scans for later

1. Click **Queue list** or **Queue selected** in the header from anywhere to save a detailed scan of the current list, item, or recipe. For a quick Watchlist or Favorites scan, open **Scan queue** and click **Queue quick prices**. The queue also has shortcuts for Cooking and Alchemy. Filters and quantities are captured when you add a group.
2. Open the Auction House and click **Run queue**. Groups run in order. When an item is queued for both modes, the detailed scan takes priority and uses the largest requested batch quantity. You can scroll, change filters, and inspect items while a scan runs.
3. Use **Stop** to interrupt the current scan. Queue entries are saved by market for reuse and can be removed with **Remove last** or **Clear queue**.

WoW saves the addon database in `_forever_/WTF/Account/<account>/SavedVariables/MarketLedger.lua`. It includes the latest scan and up to 90 days of daily price history per item, recipe status, settings, and saved scan queues.

## Find unlearned Cooking recipes

1. In Market Ledger, click **Craft profit**. Open the **All professions** menu on the left and pick **Cooking**. **All recipes** shows the 131 bundled Cooking entries, including recipes you haven't learned. The **SKILL** column shows the required Cooking skill where known.
2. Open your own **Cooking** profession window in WoW and leave it open. In Market Ledger's right-hand panel, click **Sync recipe status** beside **Scan recipe**. The status line reports how many recipes are learned, not learned, or unchecked for the current character.
3. Click **Not learned** to see confirmed unlearned recipes, displayed in gray. **Learned** shows recipes the character knows. **Unchecked** shows recipes for which WoW hasn't supplied a status.

The same steps work for Alchemy and other supported professions. Open and sync each profession separately. Market Ledger saves recipe status per character. You can browse the catalog and sync recipe status away from the Auction House.

## Find profitable items you can craft

1. In **Craft profit**, click **Learned items** next to the profession menu. It shows finished items you can craft across all professions, sorted by highest **Unit profit** by default. When several learned recipes make the same item, the row uses the recipe with the highest estimated unit profit.
2. Set **Crafts**, open the Auction House, and click **Scan learned**. It checks all learned outputs and their ingredients, including results outside the current text filter. Shared ingredients are scanned once for the largest quantity any one batch needs.
3. Use the sort menu to switch to **Batch profit**. If the list is empty, open a profession in WoW and click **Sync recipe status** first.

## Price a crafting batch

1. Select a recipe in **Craft profit**, or use **View recipe** on an item in the Watchlist. Alternative recipes that produce the same item have separate rows.
2. Use **Add recipe** to supply a missing recipe by output item ID or link, yield, and a comma-separated list of ingredient ID and quantity pairs. For example, `2447:2, 3371:1`. The entered recipe is used for that output item.
3. Enter the number of crafts and click **Scan recipe** while the Auction House is open. The reagent list shows quantities and purchase costs, including vials and intermediate materials at Auction House prices.
   To price a whole recipe list, use **Scan list** at the far right of the action row. It scans outputs and ingredients for every recipe matching your profession, learning status, and search, including later pages. The button changes to **Stop** while a scan runs.
4. The addon estimates proceeds at the finished item's lowest observed buyout, applies the faction cut, and subtracts the cost of buying the full reagent batch. It rounds the estimated fee up to a copper. Saved estimates use the same price-age colors, and the details show the oldest scan when it is more than 15 minutes old. Missing prices or insufficient listing quantities leave the profit blank.
5. A successful sale refunds the listing deposit. When the client provides it, the window shows the estimated two-hour deposit for the batch. Enter any deposits already forfeited for this batch in **Lost deposits (c)** to include them in profit and break-even. For example, enter *250* for two silver and fifty copper.
6. Choose **Batch profit** to sort by the total estimated profit for the batch or **Unit profit** to sort by the average per finished item. A recipe that makes two items per craft divides the batch profit by twice the number entered in **Crafts**. Unit profit is displayed to the nearest copper. Recipes without enough price data to estimate profit appear last.

A scan is a snapshot of asking prices. Listing quantities and prices can change before you buy or sell. Market Ledger uses the minimum output when a recipe has a variable yield.

The recipe catalog is a snapshot extracted from the factual fields in the installed Craft Ladder 1.14.1 data set, built from Forever client build 1.60.2.71567 and supplemented with skill requirements. Some game records may be unavailable to players or lack a verified required skill. Recipes with no separate item output, such as direct enchants, can show ingredient costs. Fishing includes regular fish, trophy and bloated fish, and direct catches such as clams and wreckage containers. Quest-only fish stay out of the list. Known bind-on-pickup catches are visible and skipped by Auction House scans. The list is based on available published catch records.

## References

- [WoW Forever Auction House client API](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/AuctionHouseDocumentation.lua)
- [WoW Forever profession and Auction House API notes](https://github.com/matejkadlec/forever-addons/blob/master/docs/forever-api-notes.md)
- [Forever Auction House fees and deposits](https://umbralmarket.com/forever/auction-houses)
- [Forever potions](https://db.icy-veins.com/wow-forever/items/consumable/potion/), [elixirs](https://db.icy-veins.com/wow-forever/items/consumable/elixir/), and [flasks](https://db.icy-veins.com/wow-forever/items/consumable/flask/)
- [Herbalism requirements and farming zones](https://www.icy-veins.com/wow-forever/herbalism/)
- [Alchemy and transmute recipes](https://www.method.gg/wow-forever/all-alchemy-recipes-and-best-alchemy-consumables-in-wow-forever), [raid consumable reagent changes](https://wowfwiki.com/wiki/Raid_consumables), and [cooking recipes](https://www.zockify.com/forever/professions/cooking/recipes/)
- [Craft Ladder recipe data source](https://www.curseforge.com/wow/addons/craftladder)
- [Forever fish directory](https://oldtown.exchange/items.html) and [Whimsyfin](https://www.wowhead.com/forever/item=251524/whimsyfin)
- [Forever Fishing Co. catch index](https://foreverfishing.co/?view=fish), [WowSeer Fishing guide](https://wowseer.gg/guides/fishing), and [WOWF.IO Fishing catches](https://wowf.io/en/professions/fishing/catch)
- [Starter recipes and item IDs](https://db.icy-veins.com/wow-forever/items/13510) · [Greater Mana Potion](https://db.icy-veins.com/wow-forever/items/6149) · [Elixir of Minor Defense](https://db.icy-veins.com/wow-forever/items/5997)
