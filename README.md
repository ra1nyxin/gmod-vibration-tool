# Vibration Tool / 震动附加

Version 1.1.1. A Garry's Mod Sandbox tool that applies a persistent physical vibration to an entity.

- Left click an entity to apply or update its settings; right click to remove vibration.
- Adjust strength, frequency, angular strength, and vertical bias in the tool panel.
- Moving physics objects and ragdolls receive mass-scaled impulses. In ordinary mode, frozen physics objects stay frozen.
- Fixed vibration unfreezes physics objects and uses bounded position and angle targets around their original pose. Picking one up with the physics gun releases its position while keeping vibration active.
- The effective frequency cannot exceed the server tick rate. Fixed vibration requires physics objects; NPC and NextBot movement depends on their implementation.
- NPCs and NextBots use their available movement interfaces; results depend on their movement implementation.
- Vibration settings are stored with duplicator copies. Undo restores the previous settings.

Players, the world, and entities without a supported movement interface cannot be targeted. Requires Sandbox or a compatible gamemode and must be installed on the server for multiplayer.
