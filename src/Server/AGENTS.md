# Server — PC1's lane

PC1 (`/pc1`) owns everything in this folder plus `tests/server/**`.

- `init.server.luau` is the entry point; register services there.
- Server is authoritative. Validate every client intent for type, range, cooldown, distance, and state.
- Never trust client-supplied money, damage, inventory, spawns, or purchases.
- `selene src/Server` and `lune run tests` must pass before committing.
