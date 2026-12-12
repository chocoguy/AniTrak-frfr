# AniTrak
## An Anime tracking app for iOS and ipadOS built with SwiftUI.

![alt text](https://mangogravy.com/AniTrakIcon.jpg)

## Overview

AniTrak lets you build a personal library of anime (imported from an online database or added by hand), track your episode-by-episode progress, and see stats about your watching habits. It's built entirely in SwiftUI with SwiftData for local persistence and iCloud sync, so your data follows you across devices.

I have a public TestFLight release planned, Not sure about the app store.

The app is organized into four tabs: **Track**, **Stats**, **Seasonal**, and **Library**.

Anime data is sourced from AniList and MAL through my API in the [VanillaCoffeeSoft Website](https://vanillacoffeesoft.net/Api.html).

It's a very niche app, I wonder if anyone will use it...

## Features

### Track
Your watchlist and the heart of the app.
- Track each anime with a status: *Plan to Watch*, *Watching*, *On Hold*, *Completed*, or *Dropped*.
- Increment episodes with a single swipe; progress bars and watch counts update instantly.
- Filter by status and sort by recently watched, title, progress, or episodes watched.
- Search across your tracked titles.

### Anime Detail & Editing
Tap any tracked anime for a full detail and management screen.
- **Increment episode**, **Put On Hold**, **Drop**, **Insta Complete**, and **Rewatch** actions.
- **Edit the episode count** at any time — useful when a season adds episodes later or was imported with an unknown count. Changing the total automatically reconciles your progress and status (a completed show reopens to *Watching* when new episodes appear).
- Rate the anime with a 0–10 **Your Score** slider.
- Choose which title variant to display (original, short, romanized, or kana).
- View full details plus MyAnimeList score, rank, and community stats, synopsis, studios, tags, and air dates.

### Stats
Insights into your watching, powered by Swift Charts.
- Headline cards: titles tracked, episodes watched, total time watched, and mean score.
- Watch-status donut chart.
- Breakdowns by top genres, media types, release decade, season, and air day.

### Seasonal
- Browse the current anime season pulled live from MyAnimeList.
- Add any title to your tracking list with one swipe; already-tracked shows are marked.

### Library
- Browse every anime you've added, whether tracked or not.
- Search and sort by recently added, title, or year.
- Badges highlight tracked and locally-created titles; swipe to start tracking.

### Adding Anime
- **Auto:** search an online database (backed by a companion API that proxies MyAnimeList), with an optional *Force MAL Search*. Rich metadata — poster, synopsis, scores, studios, tags — is imported automatically.
- **Manual:** create a local entry by hand for anything not in the database.
- If an imported title has no episode count, AniTrak prompts you to enter one.

## Tech Stack

- **SwiftUI** — UI across iPhone (and adaptive navigation).
- **SwiftData** — local persistence, with **CloudKit / iCloud** sync via flattened models.
- **Swift Charts** — the Stats visualizations.
- A companion **.NET backend** API for search, seasonal data, and MyAnimeList sync.

## Status
Version 1 is done, Look at the Todos for stuff I plan to add
 [`Todos.md`](Todos.md).
