# Mastery and The Odd

New journeys start with Nobody at F. Rank is derived from Mastery Points awarded once per completed character challenge. The point thresholds are 0, 100, 250, 450, 700 and 1,000 for F through S. Challenge rewards are 25, 50, 75, 100 or 150 MP. The ledger can keep earning MP after S. Scraps and save-wide Accomplishments are separate.

| Rank | Reward |
| --- | --- |
| F | Exclusive main, dodge, signature special and innate passive where implemented |
| D | Second special and first interchangeable special slot |
| C | Second passive, first interchangeable passive slot and an applicable ultimate |
| B | Third special and second interchangeable special slot |
| A | Third passive and second interchangeable passive slot |
| S | Mastery accent, portrait border and emblem |

The journal knows the full roster and shows each prerequisite when selected. A guest marked Available can be invited without spending currency. The Switch Guest button is available outside dungeon runs. Unimplemented guests stay gray and cannot be selected for gameplay. Hyppoe requires S on all sixteen other guests.

| Guests | Prerequisite |
| --- | --- |
| Nobody | Starting guest |
| Rat, Puddle | Nobody D |
| Mole, Clown | Rat C |
| Brick, Pigeon | Puddle C |
| Zombie, Magician | Mole B and Clown B respectively |
| Turtle, Moth | Brick B and Pigeon B respectively |
| Ghost | Zombie B and Magician B |
| Mermaid | Turtle B and Moth B |
| Necromancer | Ghost A |
| DJ | Ghost B and Mermaid B |
| Toaster | Mermaid A |
| Hyppoe | All other sixteen guests at S |

Press P in a safe area to open The Odd. The first page responds to right or middle drag, wheel zoom and C to recenter. Click a node to see its requirements. Use Tab to browse implemented guests on Mastery and Abilities. Wheel or Page Up and Page Down changes pages. The Abilities preset row cycles three saved builds. Slot one is permanent. Borrowable abilities unlock through the owner's rank and use the same cooldown, power and upgrade level wherever equipped. Visit Brass to purchase existing global upgrades and special upgrades. Guest switches preserve position and current health within the new maximum.

`resources/progression/mastery.gd` defines each record as stable ID, event, target count, minimum rank index, text and MP. `scripts/progression/state.gd` listens to the event and owns permanent state. Combat, exploration, room settlement and victory emit those events. Room rewards are staged until the next room or victory so repeating a suspended room cannot duplicate mastery. `resources/progression/odd.gd` owns stable ability, guest and tree IDs. The workshop and both milestone pages use the same model.

The slot envelope and world-memory format remain compatible with 006B. The progression payload carries `mastery_version=2`. Legacy mastery is converted piecewise between the old and new rank thresholds. The migration retains unlocked guests, completed IDs, counters, existing preset data and unknown stable IDs. Legacy builds can retain already equipped Bag Bash, Splash Burst and Water Glob. The live loadout still follows the new slot layout for new selections. The checkpoint accepts missing new stats, defaulting to zero charge, no summons and the seeded defaults.

The debug sandbox starts from the backtick key in editor or debug builds. The sandbox keeps an in-memory progression model, world memory and run independent of all three slots. The first invocation saves the normal journey at its normal checkpoint before leaving it. Closing the console resumes the sandbox. Return to the title and open a journey to leave the sandbox. Use `/help` for the command list. Tab completes names and Up or Down recalls commands.
