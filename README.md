# Vordex Custom Plates

A modern and optimized FiveM script by **VordexScripts** that allows players to change the license plates on their vehicles. It supports plate changing via a command (restricted by Discord roles with monthly limits) or via a usable item.

Perfect for enhancing VIP perks and server economy on Nitro RolePlay.

## 🌟 Main Features
* **Multi-framework:** Full support for both **ESX** and **QBCore**.
* **Two Usage Methods:** 
  * Via a usable item in the inventory (`custom_plate`).
  * Via the `/plate` (or `/plates`) command.
* **Native Discord Integration:** The script communicates directly with the Discord API. No external resources like `Badger-Discord-API` are needed.
* **Monthly Limits:** Set a maximum number of plate changes per month based on a Discord role (e.g., Sponsor can use it 5x, VIP 3x).
* **Security Checks:** 
  * The player must be sitting in the driver's seat.
  * The player must own the vehicle.
  * The chosen license plate must not already exist on another vehicle in the database.
* **Discord Webhook Logs:** Detailed logging of every plate change (including the old and new plate, player name, and their Discord mention).
* **Bilingual:** Full support for English (EN) and Czech (CS).

## 📦 Dependencies
For the script to work properly, you must have the following resources installed on your server:
* [ox_lib](https://github.com/overextended/ox_lib) (For UI dialogs and notifications)
* [oxmysql](https://github.com/overextended/oxmysql) (For database communication)

## 🛠️ Installation

1. **Download the script** and place it in your resources folder (e.g., `[vordex]/vordex_customplates`).
2. **Setup Database:** Run the provided SQL code (or the SQL below) in your database to create the table for logging monthly limits.
3. **Configuration:** Open `config.lua` and set your framework, Discord Bot Token, Guild ID, and Webhook URL.
4. **Start:** Add `ensure vordex_customplates` to your `server.cfg`.

### 🎒 Adding the Item to `ox_inventory`
If you are using `ox_inventory`, you need to register the item in its configuration.
1. Open `ox_inventory/data/items.lua`.
2. Scroll to the bottom (or place it alphabetically) and paste the following snippet:

```lua
    ['custom_plate'] = {
        label = 'Custom Plate',
        weight = 100,
        stack = true,
        close = true,
        description = 'Use this item to change the license plate of your vehicle.'
    },