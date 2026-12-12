# Valor Musical

**Valor Musical** is a Portuguese music talk show and digital publication. It covers interviews, music news and artists in the real music market, with episodes published on YouTube and articles published on [valormusical.pt](https://valormusical.pt).

This repository holds the show's website, live at [valormusical.pt](https://valormusical.pt). The site was built with **Grok Builder** and is authored by **Filipe Hanssen**, a musician and music teacher who builds Maestro, an interactive AI music mentor.

## Objective

Give the talk show and its publication a single, clear home on the web: episodes, articles, guests and ways to take part, presented in Portuguese for a Portuguese-speaking audience.

## Where It Stands

A standard, finished and production-ready website, running live at [valormusical.pt](https://valormusical.pt) on PHP 8.3 and MySQL. It includes:

- Public pages for the show: home, programme, about, episodes, articles, guests, the hall of fame (`/mural-da-fama`), advertisers, contact and participation.
- A pre-interview form for guests.
- Episodes and clips listed automatically from the show's YouTube channel feed, cached on the server.
- A private editorial area (`/login` and `/admin`) for managing articles, guests, episodes and advertisers.

## Where It Aims to Go

Keep growing the publication with new episodes, articles and guests, without changing what already works.

## About the Author

**Filipe Hanssen** — Musician and music teacher building Maestro, an interactive AI music mentor.

## Deployment

The site is deployed from this repository to Hostinger through Git:

1. In hPanel, open **Advanced → Git**.
2. Connect this repository (`filipehanssen/valormusical`) to the `public_html` folder.
3. Branch: `main`.
4. **Pull** after each change on GitHub.

*Notes:* `app/config.php` (which holds the database credentials) is not tracked in Git and lives only on the server; for a fresh install, copy `app/config.example.php` to `app/config.php` and fill it in. Photos in `studio/` and `uploads/` also stay on the server and are not part of this repository.
