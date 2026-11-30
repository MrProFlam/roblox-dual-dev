# Client — PC2's lane

PC2 (`/pc2`) owns `src/Client/**`, `src/Gui/**`, and `tests/client/**`.

- `init.client.luau` is the entry point; register controllers there.
- Render state received from the server and send intents through the frozen remotes.
- Never decide authoritative values: money, damage, inventory, spawns, or purchases belong to the server.
- `selene src/Client src/Gui` and `lune run tests` must pass before committing.
