# Ubermoc-Forever

Current version: 1.4.137. Made for World of Warcraft: Forever only.

A default look for World of Warcraft: Forever that works 100% with a controller. It is designed for the **Steam Deck** and the **Steam Controller** and also works with PlayStation 5, Xbox and Nintendo Switch controllers. It uses only Blizzard's own art, frames and button pictures, so it looks like it has always been part of the game.

![The Ubermoc Forever entry in the game menu, directly above Options](docs/images/game-menu.jpg)

![The key binds window on a Steam Deck, with the four holds, the button pictures and the legend](docs/images/key-binds.jpg)

## Screenshots

![The game on a first login: its own bars, the objective tracker and every frame in the default layout.](docs/images/first-login.jpg)

*The game as it looks on a first login, before anything is set up.*

![The gamepad layout turned on: one row of action buttons at the bottom with the controller button pictures X, A, B and Y.](docs/images/gamepad-first-login.jpg)

*The gamepad layout on a first login: one row of the game's own action buttons at the bottom, each with the controller button it is bound to.*

![Fading in use: the interface is faded out of the way and the bags show in the corner.](docs/images/mouse-over-bags.jpg)

*Fading in use: almost the whole interface is out of the way, and the parts you choose come back when you point at them.*

![In an instance out of combat: only the player frame and the minimap are left on screen.](docs/images/instance-no-combat.jpg)

*In an instance out of combat: only the player frame and the minimap are left on screen.*

![Travelling on a flight path with the interface faded completely.](docs/images/traveling-immersion.jpg)

*Travelling: on a flight path the interface fades out completely.*

![Out of combat while questing: only the gamepad row and the player frame are on screen, and an ability's tooltip shows when you point at it.](docs/images/out-of-combat-tooltip.jpg)

*Out of combat: the gamepad row and little else. Pointing at a button shows its tooltip.*

![In combat: the target frame, the experience bar and the minimap come back, with the gamepad row at the bottom.](docs/images/in-combat.jpg)

*In combat the target frame, experience bar and minimap come back by themselves.*

![The mailbox opened with a controller: the gold highlight on a letter and a legend under the window (A Select, B Close, X Take all, bumpers change tab), with the bags open.](docs/images/controller-mailbox.jpg)

*The game's own windows with a controller: a highlight moves with the D-pad and a legend under the window says what each button does. X takes everything from the mail.*

![The Y menu on a poison in the bags: Use, Use on Main hand, Use on Off hand, Pick up, Delete and Sort bags.](docs/images/item-menu-poison.jpg)

*Y on a bag item opens a menu: a poison can go straight onto your main hand or off hand weapon.*

![The Y menu on an armor kit: Use on Chest, Legs, Feet or Hands, each naming the item it goes on.](docs/images/item-menu-armor-kit.jpg)

*An armor kit offers every piece of gear it can go on, by name.*

![The character window: A on a gear slot opened the equipment flyout, with the game's compare tooltip beside it.](docs/images/equipment-flyout.jpg)

*On the character window, A on a gear slot opens the game's equipment flyout to swap pieces, with the compare tooltip.*

![The spellbook: Y on a spell offers Bind to action bar.](docs/images/spellbook-bind.jpg)

*Y on a spell in the spellbook binds it to your action bar: press the button combination you want it on.*

![A custom nameplate: the unit's name with its health percent in red beside it, no health bar, and the level in the game's own spot.](docs/images/nameplate-name-as-health.jpg)

*Custom nameplates: no bar, just the name and the health left. The name carries the health, and the percent sits beside it in the reaction colour.*

![Name-only nameplates on a friendly player and two animals, each with its level and health percent; a damaged animal shows 37 percent in yellow.](docs/images/nameplates-health-and-levels.jpg)

*Name-only plates: friendly players keep their level, and the percent changes colour as an enemy is hurt (green near full, yellow, then red).*

![Ironforge crowd: every player has a name-only nameplate with a health percent, with the controller mailbox and the bags open.](docs/images/nameplates-crowd-mail-bags.jpg)

*A crowded city stays readable: name-only plates instead of a wall of health bars, with the controller mailbox and the bags open.*

![Cinematic camera while talking to a gryphon master: black bars top and bottom, dark edges, the dialog window on the left with the controller legend, and everything else hidden.](docs/images/cinematic-gossip.jpg)

*Cinematic camera: when you talk to an NPC the camera moves in, black bars and dark edges come in, the rest of the interface is hidden, and the dialog shows what each controller button does.*

## What it does now

- Detects your controller and offers to set the default key binds the first time you play.
- Default binds in four layers (nothing held, Shift button held, Ctrl button held, both). Steam Deck and Steam Controller hold R4 and R5; every other controller holds the triggers. Bumpers target the nearest enemy and friend; Select is the map (with Shift the character panel, with Ctrl the spellbook, with both the talents); Start closes what is open and then opens the game menu (with Shift all bags, with Ctrl the professions, with both the group finder); interact and jump are on the back buttons.
- Cinematic camera while you talk to a quest giver or gossip NPC: the camera moves in and turns to the NPC, black bars (thickness adjustable) and dark cloudy edges (how far they come in adjustable) come in, nameplates and everything else except the dialog and tooltips are hidden, while the game's own quest window stays exactly as it is. Everything is put back when the talk ends. Cinematic mode on the Game page turns it off.
- Pet wheel (hunters and warlocks): your pet's stance and abilities stand beside its portrait in place of the game's pet bar. Gold corners mean the pet uses an ability by itself, grey means it is switched off. Hold R4 + L4 (Shift and the interact button; another one can be chosen) for the wheel of the game's own controller mode, with attack, follow, move to, the stances and the abilities: flick the right stick to one and back, or press the button shown on it. You keep running meanwhile, and letting go of the held button over a choice selects it too; with the stick in the middle it only closes. Choosing an ability switches it on or off, Y uses it. It is made to work in combat and opens next to the unit frames.
- Ground markers: in a group, hold R5 + L4 (Ctrl and the interact button; another one can be chosen) for a wheel with the game's eight markers and flick the right stick to one. It goes on the ground where the pointer dot is. Y takes one away, or all of them. In a raid only the leader and assistants can place them.
- Warlocks get a Healthstone macro that keeps itself up to date: it uses the best Healthstone you carry, and makes one of your highest rank when you have none (with only a lower one it uses that in a fight and makes the better one out of it). A Fear macro casts on the enemy under the mouse or the pointer dot, else on your target. A Drain Life macro sends your pet too and does not start over when you press it again while it drains. A Voidwalker macro summons it, or sacrifices it when it is out; a Succubus macro summons it, or seduces your target when it is out. The Combat page has the switches and opens the macro window. Press Y on a macro there, any of yours, to put it on a button.
- Quest and gossip windows show the A or B picture on the game's own Accept, Decline and Goodbye buttons, which keep their normal look. They are part of cinematic mode: switching it off on the Game page hides them.
- An NPC with exactly one quest and nothing else to say opens that quest's Accept / Decline page by itself (part of cinematic mode). The game's "experimental feature" warning that a camera change would raise is closed for you while a talk starts.
- Chat lines that fade out by themselves a few seconds after they appear (starting at 5 seconds, then a 3 second fade), with the time settable in the options window. The Bars and chat page holds these settings and the opacity of each chat part (window, tabs, edit box, buttons); a faded chat window and edit box appear while a line arrives or you type, then fade back the same way. Every chat part (window, tabs, edit box, buttons) can hide itself until you use the chat and fade out a few seconds after; only the chat window shows on a new message.
- Interact on an enemy, a player, or a target you cannot interact with opens its right-click unit menu next to the target frame, with the highlight on the top entry. A corpse to skin, something to loot or an NPC next to you still gets the key first. It works on enemies in combat too (the Game page turns it off).
- A on "Target Marker Icon" in that menu opens a marker menu built with the game's own menu code (the game's marker names and icons, 8 down to 1 then None): A sets the marker and closes the menus, B closes the menu.
- A gamepad layout (Bars and chat page): one row of the game's own action buttons at the bottom that shows action bar 1, 2, 3 or 4 as you hold the modifiers, each button with the controller button it is bound to (hanging over its top edge, and the other binds of the held combination such as jump or targeting get a slot with their name, the face buttons in black and white unless you choose colour). Cooldowns show the game's countdown numbers with a bright line sweeping round instead of the dark swipe, and an ability out of range gets a slight red hue on its button picture. The game's bottom art is hidden for good (no mouse-over brings it back) and empty buttons are removed; the end caps (dragons) are hidden with the rest. The micro menu, bags and XP bar stay where the game puts them (the first time, a question offers to open Edit Mode; later "Move the bars" on the Bars and chat page does); they, and the bar itself, have their own fading there, and a button opens the game's Edit Mode to move them.
- A new install starts with the author's own settings (the gamepad layout on, the fading values, the chat and cinematic settings); an install that already has settings is not changed. Our question windows say which controller button answers them (A, B, or X for a third choice), and the layout offers to open the game's Edit Mode to move the micro menu, bags and XP bar, and to open Gameplay > Action Bars when a bar you use is switched off.
- A white aim dot for ground spells (Heroic Leap, Blizzard, Rain of Fire), shown only while you aim one, with its start distance and size on the Combat page of the options window.
- A pointer dot (Combat page): the dot stays in the middle of the screen while you play and takes the color of what is under it. Spells on your bars go to what is under it unless you have a target of your own ("Spells go to the dot"), and macros with @mouseover reach it too. It catches an enemy it is close to, not only one right under it ("Catches what is near").
- Buttons on the world map lead the quest arrow to the nearest auction house, flight master or repairer, and to your class and profession trainers and the nearest innkeeper.
- With Enchanting, the tooltip of gear says what it disenchants into and whether disenchanting it, a vendor or the auction house brings the most. A quest reward that is worth more disenchanted than at a vendor has the enchanting picture on it.
- Better gear (Bags and gear page): when you pick up something you can wear that is better than what you have on, a window shows both with their tooltips and what changes. A puts it on, B leaves it, and the D-pad moves the window. What is better is worked out from stat weights that you can change, with ones for your class and role to start from (health and mana every 5 seconds among them). It has a switch, and you choose how much better an item has to be.
- Full bags (Bags and gear page): when loot does not fit and is worth more than something in your bags, a window shows both with their tooltips and vendor prices and offers to destroy the cheapest. A destroys and takes the loot, X shows another, Y puts the item on your own list of things that are never offered, B keeps everything, and the D-pad moves the window. "Never destroy" in the Y menu of a bag item fills the same list, and the menu of the bags window (the picture in its corner) shows it. Profession tools (skinning knives, mining picks, enchanting rods and the like), fishing poles, spell reagents and keys are on it from the start, and so are crafting reagents such as cloth, ore and herbs ("Keep crafting reagents" turns that off). A warlock can also destroy a Soul Shard there, and sees how many there are. Never quest items, items a quest in your log asks for, or rare ones.
- Flight paths you have not found, on the world map: with "Flight paths I have not found" in the list of the map button, the world map shows the flight masters of your faction that you have not found yet as pins, using the game's own flight master icons. A pin goes away when you find the flight path (open its flight map or talk to the master). The D-pad reaches the pins: X on a pin (or a right-click) hides just that one, the switch hides them all, and the same list brings hidden ones back. A on a pin (or a click) puts the game's map waypoint on it if you want to go there; the quest arrow then points at that waypoint when no quest is selected. It learns which ones you already have from the flight map and from finding them, so at first it may show some you already have.
- Quest guide and arrow: the addon carries its own quest data for Forever (6087 quests, who gives and takes each one, what each objective needs, which creatures and objects drop quest items, and where they all are). A small arrow points at the next stop, with the distance and the stop under it and the stop after that: the nearest unfinished objective of the quest you focused in the tracker (the closest creature you still need, the closest one that drops an item you still need, the closest object), or where it is turned in once it is complete; with nothing focused, your own map waypoint if you have set one, else the closest unfinished objective or turn-in over your whole quest log; with an empty log, the nearest quest you can pick up that suits your level, race and class. It stays on an item until you have it. In the quest's blue area on the map it points down at 0 yards. The list of the map button has the zones with the most quests that suit your level; pick one to see it on the map. The arrow turns by the direction of the stop minus the direction your character faces (it points up when you face it). It is the old minimap quest arrow. The Quests page sets the size (16 to 128 pixels), the opacity (100 down to 10 percent) and the place (six places, or drag it with a mouse or the trackpad; kept per character). It is on from the start; a switch on the Quests page turns it off. The Game page says why the arrow is hidden when it is. The quest data comes from QuestieDB (GPL-3.0), so this addon is GPL-3.0 too. "Goes to" in that list narrows it to quests you still have to finish, or to quests ready to turn in, the closest or the lowest level first; a quest you focus yourself comes before those. When flying is quicker, the arrow leads you to the flight master and says where to fly. When your Hearthstone is ready and gets you there sooner, it says so and shows beside the arrow: hold Start to use it, or click it. An item a quest wants used shows there too, once you are at the right place.
- Leveling guide: the quest arrow leads you from level 1 to 60. It takes you to the quests worth doing in one zone, hands them in and goes on to the next zone, worked out for your level, race and class from the quests you have not done yet. The list of the map button shows your next steps and your way to 60, and lets you skip a zone, or quest after quest by name. A quest you focus in the tracker still comes first. It has a switch on the Quests page.
- Map button: a round button with a map on it in the top right corner of the world map opens a list of what you need on the way: the best zones for your level, dungeons and grinding spots, dungeon maps, what the quest arrow goes to, the steps of the leveling guide, dropping the unfinished quests of a zone, and which buttons are on the map. "Buttons on the world map" on the Quests page switches them all.
- Class trainer button: a round button with the picture of your class in the top right corner of the world map. Press it and the quest arrow leads you to the nearest trainer of your class, picks again as you move, and says so when a flight or a boat gets you to one sooner. It ends when you talk to the trainer or press it again.
- Innkeeper button: a second round button, with a Hearthstone on it, does the same for the nearest innkeeper of your side.
- Profession trainer button: a third round button, with an anvil on it, opens a list of the professions you have. Pick one and the quest arrow leads you to the nearest trainer who still has something to teach you at your skill. With no profession yet the list has all of them.
- Best dungeons: the same window as the grinding spots shows the two best dungeons for your level, the quests you have left there and where the entrance is, Forever's nine new dungeons included. A puts your waypoint on it. X has the quest arrow lead you to everyone who has one of its quests for you, the nearest first and through the quests that come before them, and then to the entrance. Y, or "Back to the leveling guide" in the list of the map button, gives the arrow back to the leveling guide.
- Dungeon quests: the left trigger on a dungeon in that window, or "Dungeon quests and their chains" in the list of the map button, shows all its quests for your side and class. Beside each stands the whole chain that leads to it: what you have done, what you have, and the next one with who gives it and where. A has the quest arrow lead you through that chain from pickup to pickup until you have the quest, and X fetches all of the dungeon's quests. Left and right show the other dungeons.
- Dungeon maps: open your map inside a dungeon or raid and you see its map, with a numbered pin on every boss, the bosses in order beside it, a tip for the harder ones, and a tick on those that are dead. All 34 dungeons and wings are there, Forever's nine new ones included, and nine raids. Outside, "Dungeon and raid maps" in the list of the map button opens any of them, and so does the right trigger on a dungeon in the list of best dungeons. It uses only pictures the game has. The game does not tell addons where you stand in a dungeon, so that is not shown.
- Grinding spots: a window with the best places to grind at your level, from the list of the map button: the area, every mob with its level, where it is on the map, and what players measured there. A puts your waypoint on it. Over 220 spots for levels 5 to 60, each checked against the game's creature data, Forever's new zones included.
- The way on foot: the quest arrow leads you along roads, through gates and up stairs instead of straight at the stop, and says when the stop is above or below you. It goes round hills too steep to walk up and keeps to the roads where that is not much further. While it works out the way, on a new map for example, a loading ring turns beside it. It learns from your walking: where you run against something the maps do not know, it leads you round from then on. The arrow is in 3D: it lies flat on the ground and tilts up where your way climbs and down where it drops. Gold dots show the way on the minimap and the world map. Each has a switch on the Quests page. Where there is no way at all (a dungeon, for example) the arrow points straight at the stop. Boats, zeppelins and the tram: when the next stop is across the water, or a ride gets you there much sooner, the arrow leads you to the right dock, says what to take, and goes on from the other side. The Darnassus portal counts too. A switch on the Quests page turns it off. When the next boat comes, flights and lifts are not part of it. The walking maps and the route finder are those of Shortest Path Forever by cjber (GPL-3.0-or-later).
- Y on a bag in your bags puts it in one of your bag slots, showing on each slot how many more or fewer slots you would have. With your bags open, the highlight also reaches the bag bar: Y on a bag slot (on the bag bar, or in the bag window with a controller) lists the bags you carry that fit it, each with the slots it gains in green or loses in red; A swaps it in. X on a reagent bag puts it in the reagent bag slot, and with no bag slot free X on any bag lets you choose which one it replaces. Soul bags, quivers and ammo pouches work too.
- Y on a locked box in your bags offers Pick Lock when your rogue knows it, with the Lockpicking skill it needs.
- Find my best graphics: one press on the Game page measures what each graphics setting costs on your computer while you stand still, and sets the best picture that holds the frame rate you chose (30 to 165). Nothing changes by itself after that, and one press puts your old settings back.
- Zoom out further: the camera zooms out as far as the game allows, further than the slider in the game's own settings. On the Game page, "Zoom out" also has 2 and 3 times as far, and the game's own distance.
- Fast loot: with the game's Auto Loot on, everything is taken the moment the loot opens; the loot window only shows if something is left. Not while you are the master looter. On the Bags and gear page, where Loot speed chooses how the loot is taken: "All at once" takes everything at once, "One by one" (the default) takes it one slot at a time, 0.033 seconds apart, newest first — a short note under the row says what the two do.
- Profession guide: a tab on the side of the profession window, a tab at the bottom of the auction house, and a line in the list on the world map. It covers every profession, yours first (D-pad left and right). "Level up" is the cheapest way from your skill to 300: each thing to make, how many, to which skill and where to learn it, and under it the materials it uses. On a recipe that a vendor sells, A has the quest arrow lead you to the nearest one. "Shop to level" is what you still have to buy for that, for the next step, the next rank or all the way. "Shop to sell" lists what you can make at a profit: put on it how many you want to make, and under each stands what to buy. A material you can also make, like a bolt of linen, shows both ways with the difference in price: the cheaper one is used, and A takes the other. "Make money" says what each thing you can make costs and earns, at the auction house after its cut and at a vendor, with the deposit and what is left if it fails to sell once. At the auction house A opens an item of the list with the amount filled in; you press Buy, then the next one comes up. A vendor that has things on your list asks once whether to buy them. Nothing is bought without your press. Open each of your profession windows once so your recipes are known. The numbers are estimates from the prices last seen.
- Buy to disenchant: with Enchanting, a "Disenchant" tab at the bottom of the auction house lists the gear for sale for less than what it disenchants into brings: its price, what the materials you can count on sell for after the auction house's cut, and your profit, the most first. Beside it stands what the item can give and how likely, the Enchanting it needs and what you have, and the most you should pay. A searches for it, and you buy it yourself. What an item gives is chance, as it was recorded in Forever, so a rare, expensive result does not count for more than the usual ones: an item is listed when it pays for itself at least two times out of three, and it says how many times out of 100 you come out ahead. It says how old the prices are, and what is sold by now leaves the list. Left and right on the D-pad go to the bags beside it and back.
- Quick way to your bags: at the auction house, press left or right twice quickly on the D-pad to jump to your open bags on that side, and twice the other way to jump back to where you were.
- Buying at the auction house: the page of an item opens on its first auction, and A there buys it out (or bids, when it has no buyout) after the game's own question. For goods sold by the piece the highlight starts on Buy. The triggers go through all the tabs at the bottom.
- Auction prices (Bags and gear page): open the auction house and the prices of everything for sale are read and saved. From then on the tooltip of an item says what it goes for, wherever you are: the lowest price for one, for the whole stack, how many were for sale, and when. If you use Auctioneer, the same scan fills Auctioneer too. The addon Profession Planner gets its prices from here as well, so it needs no other auction addon.
- At a vendor: grey items are sold and your gear is repaired, paid from the guild bank first when your guild allows it, otherwise from your own money. Each can be switched off on the Bags and gear page of the options window.
- Name-only nameplates on the Combat page: "Enemies: name only" and "Friendly: name only" (both on by default). A plate shows the unit's name with no health bar: the game's bar, level and highlight pieces on that plate are made invisible (alpha 0), and each one gets back the alpha it had when the option goes off. Friendly players use the game's own name-only setting, whose previous value is kept so it can be given back. Two more buttons on the same page, both on by default: "Name is the health bar" — the name keeps its colour (class colour for a player, reaction colour otherwise) and the part standing for the missing health is a white copy of the same letters, clipped by a bar of ours — and "Health percent", the percent written to the right of the name in the reaction colour. They only matter while one of the name-only buttons is on; both off gives the plain name look.
- Rare marker on the Combat page: a silver star beside the name of a rare enemy, a silver dragon for a rare elite.
- Kill marker on the Combat page: a skull next to your debuffs above an enemy's name when the DoTs you have running on it will kill it. On your target the skull is red when the spell you are casting, or your class's finisher (Execute, Hammer of Wrath, Shadow Word: Death, Shadowburn, Eviscerate, Ferocious Bite), will finish it, with your DoTs counted in. The option names the finisher of the class you play. The numbers come from the spells' own tooltips, at the low end of their range; armor, resistance and critical hits are not in them, and weapon poisons and ground effects are not counted. It needs the game in English for now.
- "See players from further away", on the same page. The game shows nameplates only up to a distance from the camera (its own values: 45 yards for units, 40 for players) and has no settings row for it. On writes 45 into both of the game's distance settings (so players' plates reach as far as units'); Off gives back the values you had before. Nothing is written during combat, and what waits is applied when the fight ends.
- The options window has a tab for each page: Binds, Bars and chat, Fading, Quests, Combat, Bags and gear, and Game. Each page is a short list of sections: A opens one, the bumpers go from one to the next, and what cannot be used right now is left out. The window opens again on the line you left. One setting per line: up and down go from line to line, left and right change the value, and a panel on the right says what the setting does. The triggers change page. Everything a player needs is on a page; nothing has to be typed.
- The options window shows the version you are on in its title.
- Moving things in the game's Edit Mode with the controller: the D-pad puts the game's pointer on the next piece or button, the left stick moves it freely, A selects, and holding A drags a piece. When it asks whether to save, the pointer is on the first answer already. "Move things in Edit Mode" on the Game page turns it off.
- Everything the addon draws is made of the game's own pieces: the check boxes, boxes with arrows, sliders and scroll bar of its Settings window, the red buttons of its game menu, the frames of its action buttons, and its sounds. "Sounds" on the Game page turns the sounds off.
- Reset all settings, on the Game page: puts every setting back to how a new install has it. Your controller binds and the flight paths you found stay, it asks first, and Undo the reset brings your settings back. Reload UI does what typing /reload does, with one press, and so does the Select button while the options window is open.
- A Fading page in the options window: set how see-through each part of the game's interface is (about 110 parts: the main bar's end caps and border, every action bar, unit frames in parts, the minimap in parts, the objective tracker, chat, menus, alerts, widgets, nameplates) in combat, on a flight path and out of combat, from 0 to 100 % or hidden for good. A single mouse-over opacity can bring any faded part back while you point at it. Parts you do not set are never touched. Four presets set the whole screen at once (All visible, Quiet, Fight only, and My own, which keeps what you set yourself), a small picture of the screen shows and picks the big parts, and Undo takes back the last 20 changes.
- On the character window, A on a gear slot opens the list of items that fit it (the game's own equipment flyout); A equips the one you pick, B closes the list.
- Start steps like Esc: it closes what is open, clears your target, then opens the game menu.
- An "Ubermoc Forever" entry in the game menu, above Options. Change or clear any bind, or set the defaults, with an undo. A legend of the buttons changes to fit the page, and the bumpers switch between the four layers.
- Move around the game's own windows (bags, character, spellbook, professions, map, mail, the game menu and question windows) with a highlight, without Blizzard's built-in controller interface:
  - The game's own controller pointer shows beside what is selected (Game page), and an item's tooltip shows beside your bags.
  - D-pad moves a glowing highlight, A clicks, X right-clicks, and B closes the window you are in, then jumps to the next open one. On a bag item X does the item's own right click, which uses it: a recipe is learned, a hearthstone, a poison, an armor kit, an oil or a stone is used, a bag is equipped, and at a vendor the item is sold. On a piece you wear, X uses it (a trinket). The legend shows X ("Use" over an item, "Right-click" at a vendor) whenever X has something to do. The Y menu keeps its own entries for poisons, oils, sharpening stones, armor kits and enchants, and lists the pieces you wear that they fit. If something does nothing, Errors on the Game page lists any error the addon caught.
  - The triggers go left and right through the tabs of a window (those at the bottom, when it has two rows), and the bumpers up and down through the tabs on its side. In a window without tabs the triggers scroll the list you are in; with nothing to scroll they stay your own bind, so a spell put on the right trigger still fires. The D-pad goes through a list row by row and the list moves along until its end, and the right stick scrolls a quest's text or a long list.
  - Drop-down menus open and the highlight jumps into them; new windows, like an opened letter in the mail, take the highlight.
  - In quest and conversation windows the controller buttons are part of the window: A and B stand on its own Accept and Decline buttons, and the rest on the bar between them. When a quest lets you choose a reward, a gold coin marks the one a vendor pays the most for; A picks one, and A again completes the quest.
  - What each button does stands inside the window, in the free room of its bottom bar or beside its title, and only where there is no room in a small bar outside it. It can be switched off to always have the bar outside. And the item's tooltip shows beside the highlight on whichever side has room.
  - Quest and gossip windows start on their first option (or the Accept, Continue or Complete button). A accepts, B declines.
  - When a battleground or a dungeon group is ready, A enters and B leaves the queue; role checks, group invites and ready checks work the same way. Not in a fight: the buttons are yours then, and go to the window when the fight ends.
  - Trainers: A selects a skill, X trains it.
  - Talents: A puts a point in, Y takes one out (hold it to take back everything you just placed), X applies your changes.
  - Enchanting: X shows the items you can enchant, A picks one, and X enchants it, as often as you like.
  - Crafting: pick a recipe with A, and X creates all you have the reagents for.
  - One button fishing: with a fishing pole in your hand the interact button casts, takes the fish when you press it at the splash, and casts again. Music and background sounds go down while you fish, so the splash is easy to hear, and your own sound settings come back after.
  - Mailbox: X on a mail with an item or money takes everything in it.
- Y opens a small menu on what the highlight is over:
  - A bag item: use or sell (at a vendor: both; at the auction house: Sell at auction, and Post auction once an item waits in the sell slot; X puts a bag item into the sell slot, and X again posts it for the price that stands on the button), use on the piece it fits (poisons, sharpening stones and oils on your weapons, armor kits on the armor they name, scopes on your ranged weapon), what your professions can do with it (disenchant, prospect, mill, open a locked box with Pick Lock or a skeleton key, or open the profession whose recipes use it), pick up, delete, sort bags.
  - A worn item: use it, or use anything from your bags that fits it, or pick it up.
  - A spell in the spellbook: bind it by pressing buttons. Hold your paddles and press the button you want (a back button that Steam Input turns into a key works too). If that combination already triggers an action slot, the spell goes there. If it is free, the spell goes in the first empty slot on a visible bar and the combination is bound to it. If it is already used for something else, the game asks if you want to replace it.
- In combat your buttons go straight back to your own binds. Windows stay open but do not take your buttons, and they will not open in combat.

The full description is in [docs/DESCRIPTION.md](docs/DESCRIPTION.md).

## Works together

Four projects made to be used together, so you can play World of Warcraft from the couch with only a controller:

- **[Ubermoc UI](https://github.com/ubermoc/Ubermoc-UI)** ([CurseForge](https://www.curseforge.com/wow/addons/ubermoc-ui)): the controller-first addon for World of Warcraft: Forever. It makes the game playable without a mouse or keyboard.
- **Ubermoc Forever** (this addon): a default look for Forever made for the Steam Deck and Steam Controller, and it works with other controllers too.
- **[Ubermoc Speech](https://github.com/ubermoc/Ubermoc-Speech)**: a Decky plugin for typing. Hold a button, speak, and your words are typed into chat or anything else with focus.
- **[Ubermoc Warcraft Mod Updater](https://github.com/ubermoc/Ubermoc-Warcraft-Mod-Updater)**: a Decky plugin that installs and updates these addons from GitHub releases in Gaming Mode.

## Install

The easy way is the [Ubermoc Warcraft Mod Updater](https://github.com/ubermoc/Ubermoc-Warcraft-Mod-Updater). By hand: download the zip from the [latest release](https://github.com/ubermoc/Ubermoc-Forever/releases/latest) (or from [CurseForge](https://www.curseforge.com/wow/addons/ubermoc-forever)) and extract **all three** folders, `Ubermoc-Forever`, `Ubermoc-Forever-QuestData` and `Ubermoc-Forever-Paths`, into `World of Warcraft/_forever_/Interface/AddOns`.

From the source: clone this repo, then from its folder:

```bash
bash tools/install.sh
```

It finds your Forever addon folder (Steam, an SD card, Lutris) and copies the three folders in. Run it again to update. `--link` links it instead so changes show after `/reload`; `--uninstall` removes it. Or pass the folder yourself: `bash tools/install.sh "/path/to/_forever_/Interface/AddOns"`.

## Research and tools

- `bash tools/setup-research.sh` builds a folder of reference material (Blizzard's Forever UI code, API dump, sample addons) in a `Project Support` folder.
- `docs/RESEARCH.md` is what we know about the Forever client, where each fact came from, and what is still unverified.
- `python3 tools/smoke_test.py` (needs `pip install lupa`) checks the addon offline against a stub of the game.

## Support the project

Ubermoc Forever is free. If you'd like to say thanks, donations are optional and always appreciated:

- [GitHub Sponsors](https://github.com/sponsors/ubermoc)
- [Ko-fi](https://ko-fi.com/ubermoc)
- [Buy Me a Coffee](https://buymeacoffee.com/Ubermoc)

Made by Marcos ([Ubermoc](https://github.com/ubermoc)).

## Licence
GNU General Public License version 3 (see `LICENSE`). The quest guide's data comes from QuestieDB (GPL-3.0), the walking maps and the route finder from Shortest Path Forever (GPL-3.0-or-later); see `THIRD-PARTY.md`. Versions before the quest guide were MIT.
