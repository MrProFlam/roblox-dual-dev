# Live agent dashboard

View both workers from **PC1** — no other PC required.

## How to view

Open `dashboard/index.html` in a browser on PC1 (double-click it). It refreshes every 5 seconds.

- **PC1's status** is read from the local `dashboard/pc1.json` first, so its own updates appear instantly without waiting for a push.
- **PC2's status** is read from GitHub (raw, then the API as a fallback), so you see PC2 without touching that machine.

If your browser blocks cross-origin fetches from a `file://` page, either enable GitHub Pages on this public repo and open the hosted `dashboard/index.html` instead, or serve this folder over a tiny local HTTP server.

## What the cards show

- **Phase** — what the agent is doing right now (pulling, claiming, implementing, linting, committing, pushing, done, idle, blocked, error).
- **Current task** — the task file it claimed.
- **Last action** — one-sentence description of the most recent step.
- **Last commit** — short SHA of its most recent commit.
- **Event feed** — the last 50 status writes, newest first.
- **Age** — time since `updatedAt`. A card turns red and is marked STALE after 15 minutes without an update.

## Who writes what

- `dashboard/pc1.json` — written only by the `/pc1` worker.
- `dashboard/pc2.json` — written only by the `/pc2` worker.

Both prompts require an update at the start of every run, after every loop step, and on any blocker or error. A separate heartbeat automation on each PC refreshes `updatedAt` while idle.

## Limitation

This is a last-known-state feed, not a live video. If a PC is off or its automation is paused, its card goes stale with a timestamp — that is the best any shared-file dashboard can do.
