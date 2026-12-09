# Vibration Tool / 震动附加

Version 1.0.0. A Garry's Mod Sandbox tool that applies a persistent physical vibration to an entity.

- Left click an entity to apply or update its settings; right click to remove vibration.
- Adjust strength, frequency, angular strength, and vertical bias in the tool panel.
- Moving physics objects and ragdolls receive mass-scaled impulses. Frozen physics objects stay frozen.
- NPCs and NextBots use their available movement interfaces; results depend on their movement implementation.
- Vibration settings are stored with duplicator copies. Undo restores the previous settings.

Players, the world, and entities without a supported movement interface cannot be targeted. Requires Sandbox or a compatible gamemode and must be installed on the server for multiplayer.
