# Solo Variant 1.3 — Bot Rules Reference

> By Tommaso_Martinoli. Based on the 7 Wonders Duel solo variant.

---

## Setup

- Prepare the board as a standard 2-player game.
- Choose whether the bot plays as **Sauron** or the **Fellowship**.
- Shuffle all 12 **Decision cards** facedown → place deck in bot's player area.
- Choose a **Character card** and place it near the Decision deck.
- You also need a **6-sided die**.

---

## Player's Turn

Play normally following the base game rules.

---

## Bot's Turn

### Step 1 — Landmark Purchase (check first)

The bot buys **ONE AND ONLY ONE** Landmark tile if it has enough coins:

| Chapter | Cost |
|---------|------|
| 1st     | 7 coins |
| 2nd     | 5 coins |
| 3rd     | 2 coins + number of bot Fortress pawns on the board |

**Priority:**
1. The tile that grants an instant **Conquer Victory** (places bot's Fortress in its 7th region).
2. Otherwise: **roll the die** and take the corresponding tile.

The bot performs the tile's action (see [Bot Landmark Effects](#bot-landmark-effects)).

> ⭐ **If the bot purchased a Landmark tile → SKIP TO PLAYER'S TURN.**

---

### Step 2 — Draw a Decision Card

If no Landmark was purchased:

- Reveal the **top card** of the Decision deck.
- If the deck is **empty**: reshuffle all previously-played Decision cards into a new deck, then reveal the top card.
- The bot **NEVER** discards a card to acquire Coins.

---

### Step 3 — Pick a Chapter Card

The Decision card shows:
- **① Arrow direction** — the direction (L→R or R→L) to evaluate the Chapter card area.
- **② Priority list** — 3 preferred card colors, in order.
- **③ Repeat turn symbol** — may trigger an extra bot turn.
- **④ Preferred bot card** — matches the preferred color(s) on the Character card **(D)**.

**Selection rules:**
1. Scan the Chapter area in the arrow direction; pick the **first available card** that matches the priority list in order.
2. If a priority choice is a **double-colored** card, pick the first available double-colored card.
3. If **no card** matches any of the three priorities: take the **first card** from the right or left edge (based on arrow direction), starting from the **bottom row**.

**Playing the card:**
- The bot does **not** need Skills to play a card.
- The bot **ignores** chaining icons.
- The bot **never** spends Coins to acquire a card.

---

### Step 4 — Apply Card Effects

See [Card and Symbol Effects](#card-and-symbol-effects).

The bot uses its **power (B)** on the Character card if able.

---

### Step 5 — Repeat Turn Check

After the bot plays a card: if the **repeat symbol ③** on the Decision card matches the symbol(s) on the Character card **(C)** → the bot takes **another turn** following the same rules (Steps 1–5).

---

## Card and Symbol Effects

### Grey Cards ◆
The bot does **not** use Skills to claim Landmarks or Chapter cards.

---

### Yellow Cards ●
The bot collects Coins and **only** uses them to claim Landmarks.

---

### Blue Cards ■
The bot advances on the **Quest of the Ring** track and performs any bonuses:

| Icon | Effect |
|------|--------|
| 🏰 (Remove Fortress) | Bot removes a **player Fortress** from the region with the **fewest player Units**. Roll die for ties. |
| ↺ (Repeat) | Bot does **not** take an additional turn if the current Decision card already shows a repeat turn symbol matching the Character card. |
| 1 Unit | Bot places **1 Unit** following [Red card priorities](#red-cards-), choosing from **all regions**. |

---

### Green Cards ▲
- **2 matching Race symbols**: reveal top 2 tokens from that pile, roll die to decide which to take.
- **3 different Race symbols**: reveal top token from each of the 3 piles, roll die to decide.
- The bot can claim a Race token equal to its **power (B)** on the Character card, but will not trigger doubled effects during the game.
- The bot uses the Race token as soon as possible during its turn, following [Bot Race Effects](#bot-race-effects).

---

### Red Cards ✗
The bot places **all available units** in one of the two regions shown on the card.

**Region priority (top = highest):**
1. Its **7th region** → achieves Conquer Victory.
2. A region where the bot has **neither a Fortress nor units**.
3. A region where the player has **≤ units shown** on the card, and **no Fortress**.
4. A region where the player has **≤ units shown** on the card, and **a Fortress**.
5. **Roll die** if none of the above apply.

---

### Purple Cards ☆

**① Remove Coins** `✗`: Bot always removes Coins from the **player**.

**② Remove Units** `🏰`: Bot removes player Units per icon (do this **before** movement icons), using this priority per icon:
1. Region where player has **only 1 Unit and no Fortress**.
2. Region where player has Units **connected to a bot region**, and **no player Fortress**.
3. Region where player has **only 1 Unit and a Fortress**.
4. Region where player has Units **connected to a bot region**, and **a player Fortress**.
5. **Roll die** if none apply.

**③ Move Units** `→`: Bot moves Units per icon, using this priority per icon:
1. To its **7th region** → Conquer Victory.
2. To a region where the bot has **neither a Fortress nor units**.
3. To a region where the player has **≤ units** as the number of movement icons, and **no Fortress**.
4. To a region where the player has **≤ units** as the number of movement icons, and **a Fortress**.
5. **Roll die** for each movement if none apply.

> ⭐ The bot **NEVER** moves its **last unit** from a region it already occupies, unless it already has a **Fortress** there.

---

## Bot Race Effects

### Elves 🧝
- No additional turn when playing a Yellow card if the Decision card already shows a matching repeat turn symbol.
- Bot Unit placement: follow [Red cards section](#red-cards-).
- Bot **ALWAYS** ignores Skills.

### Dwarves ⚒
- When claiming a Landmark: removes the **additional cost** (fortress pawns) but **not** the base cost (7 / 5 / 2).
- No additional turn when claiming a Landmark if the Decision card already shows a matching repeat turn symbol.
- Bot movement: follow [Purple cards section](#purple-cards-) for **both** movements.

### Hobbits 🌿
- The **Eagle symbol** counts as 1 of the 6 Races for a Support of the Races victory.
- Bot Unit placement: follow [Red cards section](#red-cards-).
- Bot gains **3 Coins ONLY** when it claims this token (ignores chaining).
- **Tom Bombadil & Eowyn's Stew**: gain 3 Coins each time they play a card with a Chaining symbol. If they take this Race token, they do **NOT** receive the 3 Coins.

### Humans 👤
- When bot plays a **Yellow card**: advance Nazgûl or Frodo and Sam **1 space** on the Quest of the Ring track.
- When bot plays a **Red card**: place **1 additional Unit** in the selected territory.
- Bot **NEVER** discards a card to gain Coins.

### Ents 🌳
- No additional turn when taking this token if the Decision card already shows a matching repeat turn symbol.
- Bot removes a **player Fortress** from the region with the **fewest player Units** (roll die for ties).
- Bot rolls the die **3 times** to determine which effect to perform (see [Purple cards](#purple-cards-) for those effects).

### Wizards 🧙
- Bot advances Nazgûl or Frodo and Sam **2 spaces** on the Quest of the Ring track.
- Bot Unit placement: follow [Red cards section](#red-cards-) for **both** placements.
- Reveal a card from the Decision deck → follow Decision card priorities to determine which card the bot plays from the **Chapter discard pile**. Ties: pick highest chapter card; ignore repeat turn if Decision card already shows matching symbol.

---

## Bot Quest of the Ring Effects

| Icon | Effect |
|------|--------|
| 1 Coin | Bot takes **1 Coin** from the reserve. |
| ↺ Repeat | Bot does **not** take an additional turn if the current Decision card already displays a repeat turn symbol. |
| 1 Unit | Bot places **1 Unit** following [Red card priorities](#red-cards-), choosing from all regions. |
| 🏰✗ Remove Fortress | Bot removes a **player Fortress** from a region where **no player units** are present. Roll die for ties. |
| 👁 (Sauron ring) | **Sauron wins instantly.** |
| 🔥 (Flame) | **Fellowship wins instantly.** |

---

## Bot Landmark Effects

### Barad-dûr
- Bot places a Fortress in **Mordor**.
- Reveal a Decision card → bot plays a card from the **Chapter discard pile** following Decision card priorities. Ties: pick highest chapter card; ignore repeat turn.

### Bree
- Bot places a Fortress and **2 Units** in **Arnor**.
- Both Units move following Red/Purple card priorities.

### Erebor
- Bot places a Fortress in **Rhovanion**.
- Bot gains **5 Coins**.
- 1 Unit moves following Red/Purple card priorities.

### Grey Havens
- Bot places a Fortress in **Lindon**.
- Roll die to determine Race pile; keep only the **top token**.
- Execute immediate effects for **Ents or Wizards** tokens (using their Race Effect clarifications).
- In the **3rd Chapter**: bot rolls the die only for Ents or Wizards piles.

### Helm's Deep
- Bot places a Fortress and **3 Units** in **Rohan**.

### Isengard
- Bot places a Fortress in **Enedwaith**.
- Discard the player's **Grey card** with the fewest icons (highest chapter if tied; prefer card with chaining if possible).
- Move Nazgûl or Frodo and Sam **1 space**, executing any bonus.

### Minas Tirith
- Bot places a Fortress and **1 Unit** in **Gondor**.
- Move Nazgûl or Frodo and Sam **2 spaces**, executing any bonuses.

### Grond *(Promo tile)*
- Bot removes a **player Fortress** from the region with the **highest number of player Units**. Roll die for ties.
- If possible, all player Units in that region **must retreat** into an adjacent region already occupied by the player.

### The Shire *(Promo tile)*
- Reveal a Decision card → bot plays a card from the **Chapter board**.
- Evaluate cards from **top-left to bottom-right**, regardless of arrow direction, while still maintaining the priority order they indicate.

---

## End Game

The end conditions are the same as the base game:
- **Quest of the Ring** victory
- **Support of the Races** victory
- **Conquering Middle-earth** victory (7 regions)

If none of these are achieved by the end of **Chapter 3**: the player present in the **most regions** (with a Fortress and/or at least 1 Unit) wins.

> **In case of a tie: the bot wins.**
