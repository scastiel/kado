# App Store Connect metadata

All copy Kadō needs to enter in App Store Connect — TestFlight first,
public App Store listing prepared for v1.0. Drafts in English and
native French. Tone follows `docs/PRODUCT.md`: sober, factual, no
emotional pressure, tutoiement in French.

**Brand**: `Kadō` (macron preserved everywhere — App Store Connect
supports it).

---

## Quick reference — field limits

| Field                  | Limit          | Where           | Status  |
|------------------------|----------------|-----------------|---------|
| App Name               | 30 chars       | App Information | ✅ 24   |
| Subtitle               | 30 chars       | App Information | ✅ 28   |
| Promotional Text       | 170 chars      | Version (any)   | ✅ <170 |
| Description            | 4000 chars     | Version (any)   | ✅ <4k  |
| Keywords               | 100 chars      | Version (any)   | ✅ <100 |
| What's New             | 4000 chars     | Version (any)   | ✅ <4k  |
| Support URL            | required URL   | App Information | GitHub  |
| Marketing URL          | optional URL   | App Information | GitHub  |
| Privacy Policy URL     | required URL   | App Information | GitHub  |
| Beta Description       | ~4000 chars    | TestFlight      | ✅      |
| What to Test           | ~4000 chars    | TestFlight      | ✅      |
| Beta Feedback Email    | email          | TestFlight      | ✅      |

Promotional Text and What's New can be updated **without** a new
review — useful to tweak messaging between builds.

---

## App Information (one-time setup)

### Name

> Kadō — Habit Tracker

(20 chars)

### Name — FR

> Kadō — Suivi d'habitudes

(24 chars)

The brand alone said nothing in a results list, and "tracker" only
lived in the keyword field — the lightest-weighted one. The name is the
heaviest, so the category goes there and the subtitle stays the pitch.
The device keeps `CFBundleDisplayName = Kadō`; only the store name
carries the descriptor.

### Subtitle — EN

> Private habits, honest score.

(29 chars)

### Subtitle — FR

> Habitudes privées, score juste.

(31 chars — one char over, alt below if needed)

Fallback FR (≤30): `Suivi d'habitudes privé et juste.` (33 — also
over). Safer fallback: `Habitudes privées et honnêtes.` (30).

### Primary Category

> Health & Fitness

### Secondary Category

> Productivity

### Content Rights
- **Does your app contain, display, or access third-party content?** No.

### Age Rating
All answers `None` → Final rating **4+**.

- Cartoon or Fantasy Violence: None
- Realistic Violence: None
- Sexual Content or Nudity: None
- Profanity or Crude Humor: None
- Alcohol, Tobacco, or Drug Use or References: None
- Mature/Suggestive Themes: None
- Horror/Fear Themes: None
- Prolonged Graphic or Sadistic Realistic Violence: None
- Gambling: None
- Unrestricted Web Access: No
- Medical/Treatment Information: No
- Contests: No
- User-Generated Content: No

### Support URL

> https://github.com/scastiel/kado

### Marketing URL (optional)

> https://github.com/scastiel/kado

(Swap to the landing page once `docs/ROADMAP.md` v1.0 landing ships.)

### Privacy Policy URL

> https://github.com/scastiel/kado/blob/main/PRIVACY.md

**Action item**: create `PRIVACY.md` at repo root before first
external TestFlight group. Content is short — we collect nothing.
Draft below in the Privacy Policy section.

### Copyright

> © 2026 Sébastien Castiel

---

## TestFlight metadata (fill this first)

### Beta App Feedback Email

> sebastien@castiel.me

### Marketing URL (TestFlight)

> https://github.com/scastiel/kado

### Privacy Policy URL (TestFlight)

> https://github.com/scastiel/kado/blob/main/PRIVACY.md

### License Agreement (TestFlight)
Accept the default **Apple Standard EULA** — no custom agreement
needed for a free, open-source app.

### Beta App Description — EN

> Kadō is a privacy-first habit tracker for iPhone and iPad.
>
> Instead of a binary streak that resets the moment you miss a day,
> Kadō uses a non-binary habit score — so your progress reflects
> real, long-term consistency without the all-or-nothing pressure.
>
> Offline-first, open source (MIT), no account required. Your data
> lives on your device and optionally syncs through your personal
> iCloud.
>
> This is an early beta. Thanks for helping shape it!

### Beta App Description — FR

> Kadō est un suivi d'habitudes privé pour iPhone et iPad.
>
> Plutôt qu'une série classique qui se remet à zéro dès que tu
> manques un jour, Kadō utilise un score d'habitude non-binaire —
> ton progrès reflète la régularité réelle sur la durée, sans la
> pression du tout-ou-rien.
>
> Hors-ligne d'abord, open source (MIT), aucun compte requis. Tes
> données restent sur ton appareil et peuvent se synchroniser via
> ton iCloud personnel.
>
> C'est une bêta précoce. Merci de m'aider à la façonner !

### What to Test — EN

> Thanks for trying Kadō!
>
> Priority areas for feedback:
>
> • Create a few habits with different frequencies (daily, N days
>   per week, specific days, every N days) and see how the habit
>   score evolves over a week.
> • Tap a habit on the Today view to complete it. Tap again to
>   undo. Long-press for partial / notes / timer (depending on
>   habit type).
> • Open the Habit Detail screen and explore the monthly calendar,
>   streak, and score-info popover (the "i" button next to the
>   score).
> • Try the Overview tab — the habits × days matrix.
> • Add the Kadō widgets to your Home screen and Lock screen. Check
>   they update after completing a habit.
> • Set up a few reminders (per-habit) and confirm they fire and
>   that the quick actions on the notification work.
> • Export your data (Settings → Data → Export JSON / CSV), delete
>   a habit, and re-import to verify the round-trip.
> • Switch your iPhone language to French and sanity-check the
>   translations feel natural.
> • Turn on iCloud sync (Settings) and check a second device picks
>   up your habits.
>
> Known gaps in this build (coming later):
> • Apple Watch companion app
> • HealthKit auto-completion
> • Siri Shortcuts / App Intents for full hands-free logging
> • Import from Streaks / Loop
>
> Report anything odd — UI, copy, algorithm, sync — by replying to
> the TestFlight invitation email or via GitHub Issues.

### What to Test — FR

> Merci de tester Kadō !
>
> Zones prioritaires pour les retours :
>
> • Crée quelques habitudes avec différentes fréquences
>   (quotidienne, N jours par semaine, jours précis, tous les N
>   jours) et observe l'évolution du score sur une semaine.
> • Tape une habitude dans la vue Aujourd'hui pour la compléter.
>   Tape à nouveau pour annuler. Appui long pour saisie partielle /
>   note / minuteur (selon le type d'habitude).
> • Ouvre le détail d'une habitude et explore le calendrier
>   mensuel, la série et la popover d'info sur le score (le "i" à
>   côté du score).
> • Essaie l'onglet Vue d'ensemble — la matrice habitudes × jours.
> • Ajoute les widgets Kadō à ton écran d'accueil et à ton écran
>   verrouillé. Vérifie qu'ils se mettent à jour après une
>   complétion.
> • Configure quelques rappels (par habitude) et vérifie qu'ils se
>   déclenchent et que les actions rapides sur la notification
>   fonctionnent.
> • Exporte tes données (Réglages → Données → Export JSON / CSV),
>   supprime une habitude et réimporte pour valider l'aller-retour.
> • Passe ton iPhone en français et vérifie que les traductions
>   sonnent naturellement.
> • Active la synchronisation iCloud (Réglages) et vérifie qu'un
>   second appareil récupère bien tes habitudes.
>
> Manques connus dans cette version (à venir) :
> • Application compagnon Apple Watch
> • Auto-complétion HealthKit
> • Raccourcis Siri / App Intents pour la saisie mains libres
> • Import depuis Streaks / Loop
>
> Remonte tout ce qui semble bizarre — interface, textes,
> algorithme, sync — en répondant à l'invitation TestFlight ou via
> GitHub Issues.

### Beta App Review — contact info
Automatic review is required the first time an external group is
added. Use:

- **First name**: Sébastien
- **Last name**: Castiel
- **Phone**: (your personal number)
- **Email**: `sebastien@castiel.me`
- **Demo account**: *not required* — Kadō has no login.
- **Notes**:

  > Kadō requires no sign-in. Launch the app and tap "Get started"
  > to create habits. Optional features to exercise: tap the "+" to
  > create a habit, tap a habit row to complete it, open Settings →
  > Data for export/import, enable iCloud sync from Settings. Source
  > code: https://github.com/scastiel/kado (MIT license).

---

## App Store listing (public launch — v1.0, draft)

### Promotional Text — EN (170 chars)

> Build long-term habits without the all-or-nothing pressure of
> streaks. Non-binary score, private by design, open source, no
> subscription. Yours to keep.

(166 chars)

### Promotional Text — FR (170 chars)

> Construis des habitudes durables sans la pression tout-ou-rien
> des séries. Score non-binaire, privé par design, open source,
> sans abonnement.

(147 chars)

### Description — EN

> Kadō is a mindful habit tracker that gives you a clear, honest
> picture of how you're building your routines — without the
> all-or-nothing guilt of a streak counter.
>
> ----------------------------
> A HABIT SCORE, NOT JUST A STREAK
> ----------------------------
>
> Kadō's core algorithm rewards long-term consistency. One missed
> day doesn't wipe your progress. A strong stretch matters more
> than a perfect one. You see the trend, not a fragile chain.
>
> ----------------------------
> PRIVATE BY DESIGN
> ----------------------------
>
> • No account required
> • No analytics, no telemetry, no advertising SDKs
> • No third-party services — only Apple frameworks
> • Your data lives on your device
> • Optional sync through your own iCloud (never on our servers)
>
> ----------------------------
> NATIVE TO APPLE
> ----------------------------
>
> • Universal app — iPhone and iPad
> • Home Screen widgets in three sizes
> • Lock Screen widgets (rectangular, circular, inline)
> • Rich monthly calendar with history
> • Full Dark Mode and Dynamic Type support
> • VoiceOver labels on every surface
>
> ----------------------------
> YOURS TO KEEP
> ----------------------------
>
> • CSV and JSON export in one tap
> • Import from Kadō backups (round-trip tested)
> • Source code on GitHub under the MIT license
> • No subscription, ever — optional Tip Jar if you want to
>   support development
>
> ----------------------------
> FLEXIBLE SCHEDULES
> ----------------------------
>
> • Daily habits
> • N days per week (e.g. 4 times a week)
> • Specific weekdays (e.g. Mon / Wed / Fri)
> • Every N days (e.g. every 3 days)
> • Binary, counter, or timer habit types
>
> ----------------------------
> BUILT IN THE OPEN
> ----------------------------
>
> Kadō is built in public. Browse the roadmap, file issues, or
> send a pull request — github.com/scastiel/kado.
>
> Localized in English and native French (not machine-translated).

### Description — FR

> Kadō est un suivi d'habitudes réfléchi qui t'offre un regard
> clair et honnête sur la façon dont tu construis tes routines —
> sans la culpabilité tout-ou-rien d'un compteur de série.
>
> ----------------------------
> UN SCORE, PAS SEULEMENT UNE SÉRIE
> ----------------------------
>
> L'algorithme de Kadō récompense la régularité sur la durée. Un
> jour manqué n'efface pas ton progrès. Une longue phase solide
> compte davantage qu'une phase parfaite. Tu vois la tendance, pas
> une chaîne fragile.
>
> ----------------------------
> PRIVÉ PAR DESIGN
> ----------------------------
>
> • Aucun compte requis
> • Aucune analytique, aucune télémétrie, aucun SDK publicitaire
> • Aucun service tiers — uniquement les frameworks Apple
> • Tes données restent sur ton appareil
> • Synchronisation optionnelle via ton propre iCloud (jamais sur
>   nos serveurs)
>
> ----------------------------
> NATIF APPLE
> ----------------------------
>
> • Application universelle — iPhone et iPad
> • Widgets d'écran d'accueil en trois tailles
> • Widgets d'écran verrouillé (rectangulaire, circulaire, inline)
> • Calendrier mensuel riche avec historique
> • Mode sombre complet et support Dynamic Type
> • Libellés VoiceOver sur chaque écran
>
> ----------------------------
> TES DONNÉES T'APPARTIENNENT
> ----------------------------
>
> • Export CSV et JSON en un geste
> • Import depuis les sauvegardes Kadō (aller-retour testé)
> • Code source sur GitHub sous licence MIT
> • Aucun abonnement, jamais — Tip Jar optionnel si tu veux
>   soutenir le développement
>
> ----------------------------
> HORAIRES FLEXIBLES
> ----------------------------
>
> • Habitudes quotidiennes
> • N jours par semaine (ex. 4 fois par semaine)
> • Jours précis (ex. lun / mer / ven)
> • Tous les N jours (ex. tous les 3 jours)
> • Types binaire, compteur ou minuteur
>
> ----------------------------
> CONSTRUIT À LA VUE DE TOUS
> ----------------------------
>
> Kadō est développé publiquement. Parcours la feuille de route,
> ouvre des issues, propose une pull request —
> github.com/scastiel/kado.
>
> Localisé en anglais et en français natif (pas de traduction
> automatique).

### Keywords — EN (100 chars, comma-separated, no spaces after commas)

> streak,routine,goals,productivity,health,watch,widget,privacy,open source,loop

(78 chars — `habit` and `tracker` moved into the name)

Do not repeat words already in the app name or title. Do not use
plurals and singulars together — App Store Search handles
stemming.

### Keywords — FR (100 chars)

> routine,série,objectif,productivité,santé,widget,confidentialité,open source

(76 chars — `habitude` et `suivi` sont dans le nom)

### What's New — first public release (EN)

> First public release of Kadō.
>
> • Non-binary habit score — inspired by Loop Habit Tracker
> • Today, Overview, and per-habit Detail views
> • Home Screen and Lock Screen widgets
> • iCloud sync (optional)
> • CSV and JSON export / import
> • Local reminders with quick actions
> • Full Dark Mode, Dynamic Type, VoiceOver
> • English and native French

### What's New — first public release (FR)

> Première version publique de Kadō.
>
> • Score d'habitude non-binaire — inspiré de Loop Habit Tracker
> • Vues Aujourd'hui, Vue d'ensemble et Détail par habitude
> • Widgets d'écran d'accueil et d'écran verrouillé
> • Synchronisation iCloud (optionnelle)
> • Export / import CSV et JSON
> • Rappels locaux avec actions rapides
> • Mode sombre complet, Dynamic Type, VoiceOver
> • Anglais et français natif

### What's New — 1.1 (EN)

> Version 1.1 — Siri, Shortcuts, and editable past days.
>
> • Siri and Shortcuts: complete a habit, log a value, or ask for
>   your score and streak — hands-free. Also available as Home
>   Screen actions and Shortcuts automations.
> • Edit past days straight from the calendar: tap any past or
>   today cell in the habit detail calendar to adjust that day's
>   completion — works for all habit types (check, counter, timer,
>   partial).
> • Fix: the Today view now refreshes correctly when you reopen
>   Kadō after midnight, so the right day is always shown.

### What's New — 1.1 (FR)

> Version 1.1 — Siri, Raccourcis et édition des jours passés.
>
> • Siri et Raccourcis : complète une habitude, saisis une valeur
>   ou demande ton score et ta série — mains libres. Disponible
>   aussi comme actions d'écran d'accueil et automatisations
>   Raccourcis.
> • Édite les jours passés directement depuis le calendrier :
>   touche n'importe quelle cellule passée ou du jour dans le
>   calendrier du détail d'une habitude pour ajuster sa
>   complétion — pour tous les types d'habitudes (case, compteur,
>   minuteur, partielle).
> • Correctif : la vue Aujourd'hui se met désormais correctement à
>   jour quand tu rouvres Kadō après minuit, et affiche toujours le
>   bon jour.

### What's New — 1.2 (EN)

> Version 1.2 — Notes, backdate, and month navigation.
>
> • Per-day notes: add a short note to any day's completion — tap a
>   day in the habit detail calendar and type in the note field.
>   Notes are included in JSON exports.
> • Backdate completions: log completions for days before the habit
>   was created. Your score, streak, and calendar adjust
>   automatically.
> • Month navigation: browse past months in the habit detail
>   calendar with the new ‹ / › arrows. Tap the month title to
>   jump back to today.

### What's New — 1.2 (FR)

> Version 1.2 — Notes, antidatage et navigation mensuelle.
>
> • Notes par jour : ajoute une courte note à la complétion de
>   n'importe quel jour — touche un jour dans le calendrier du
>   détail d'une habitude et saisis ta note. Les notes sont
>   incluses dans les exports JSON.
> • Antidater les complétions : enregistre des complétions pour des
>   jours antérieurs à la création de l'habitude. Ton score, ta
>   série et ton calendrier s'ajustent automatiquement.
> • Navigation mensuelle : parcours les mois passés dans le
>   calendrier du détail d'une habitude grâce aux nouvelles flèches
>   ‹ / ›. Touche le titre du mois pour revenir à aujourd'hui.

### What's New — 1.3 (EN)

> Version 1.3 — Reorder habits and gentle review prompt.
>
> • Drag to reorder: long-press and drag habits on the Today view to
>   arrange them in the order that works for you. Your custom order
>   syncs across devices via iCloud.
> • Gentle review prompt: after a week of use, Kadō may ask once if
>   you'd like to rate it. No interruptions, no dark patterns — just
>   a respectful ask you can dismiss forever.

### What's New — 1.3 (FR)

> Version 1.3 — Réorganisation des habitudes et demande d'avis.
>
> • Glisser pour réorganiser : appui long puis glisse tes habitudes
>   dans la vue Aujourd'hui pour les placer dans l'ordre qui te
>   convient. Ton ordre personnalisé se synchronise entre tes
>   appareils via iCloud.
> • Demande d'avis respectueuse : après une semaine d'utilisation,
>   Kadō peut te demander une seule fois si tu souhaites laisser un
>   avis. Pas d'interruption, pas de dark patterns — juste une
>   question que tu peux ignorer définitivement.

### What's New — 1.4 (EN)

> Version 1.4 — iCloud sync reliability.
>
> • Fixed a crash that could occur on iPad shortly after iCloud sync
>   was enabled. Your habits were always safe — the app just needed
>   to handle data still arriving from iCloud.
> • Settings now clearly shows when iCloud sync isn't working, instead
>   of always reporting it as active.

### What's New — 1.4 (FR)

> Version 1.4 — Fiabilité de la synchronisation iCloud.
>
> • Correction d'un plantage qui pouvait survenir sur iPad peu après
>   l'activation de la synchronisation iCloud. Tes habitudes étaient
>   toujours en sécurité — l'app devait simplement mieux gérer les
>   données encore en cours d'arrivée depuis iCloud.
> • Les réglages indiquent désormais clairement quand la
>   synchronisation iCloud ne fonctionne pas, au lieu de toujours la
>   signaler comme active.

### What's New — 1.5 (EN)

> Version 1.5 — Support Kadō.
>
> • A new Tip Jar, if you'd like to support Kadō's development.
>   Find it in Settings → Support Kadō. It's entirely optional and
>   unlocks nothing — the whole app stays free, with no ads, no
>   subscription, and no tracking. Thank you for being here.

### What's New — 1.5 (FR)

> Version 1.5 — Soutenir Kadō.
>
> • Une nouvelle cagnotte de pourboires, si tu souhaites soutenir le
>   développement de Kadō. Tu la trouveras dans Réglages → Soutenir
>   Kadō. Elle est entièrement facultative et ne débloque rien —
>   l'application reste entièrement gratuite, sans publicité, sans
>   abonnement et sans suivi. Merci d'être là.

### What's New — 1.6 (EN)

> Version 1.6 — Late nights and fairer scores.
>
> • New "Day starts at" setting. If you often log habits after
>   midnight, you can push the day rollover to as late as 6 AM —
>   one tap still lands on the day you mean, with no more
>   back-filling through the calendar. Reminders keep their own
>   times, and changing this never moves a completion you've
>   already logged.
> • Habits with a "days per week" goal now score correctly. Meeting
>   your weekly target every single week could previously leave the
>   score stuck far below where it belonged.
> • The Overview grid now shows completions logged on days the
>   schedule didn't ask for, instead of hiding them as rest days.

### What's New — 1.6 (FR)

> Version 1.6 — Nuits tardives et scores plus justes.
>
> • Nouveau réglage « La journée commence à ». Si tu notes souvent
>   tes habitudes après minuit, tu peux décaler le changement de
>   journée jusqu'à 6 h du matin — un seul appui suffit toujours,
>   sans passer par le calendrier. Les rappels gardent leurs propres
>   horaires, et modifier ce réglage ne déplace jamais une
>   complétion déjà enregistrée.
> • Les habitudes avec un objectif « jours par semaine » ont enfin
>   un score correct. Atteindre ton objectif chaque semaine pouvait
>   auparavant laisser le score bloqué bien en dessous de sa vraie
>   valeur.
> • La vue d'ensemble affiche désormais les complétions notées un
>   jour non prévu, au lieu de les masquer comme des jours de repos.

### What's New — 1.7

Lives in `docs/app-store/metadata/<locale>/release_notes.txt` and is
pushed by `make listing` — from 1.7 on, that pair of files is the copy
that ships, and these blocks are the readable record.

Drawn from the four commits since the 1.6 bump: #62 (CSV round-trip)
and #68 (every-N-days re-anchoring) are the features, #64 (dev-mode
store-swap crash) is the fix. #66 added the `KadoUITests` target and is
invisible to users.

> Version 1.7 — Spreadsheet-friendly backups, and a fairer "every N days".
>
> • Export and import your data as CSV as well as JSON. Open a backup
>   in Numbers or Excel, edit it, bring it back in — the round-trip
>   keeps everything, notes included. Pick the format in Settings →
>   Data.
> • Habits on an "every N days" schedule now count from the last day
>   you actually did them, instead of from a fixed grid. Doing one
>   early no longer leaves the following day showing as missed, and the
>   days you complete ahead of schedule now count toward your score and
>   your streak.
> • Fixed a crash that could happen when switching Dev mode on or off
>   while habits were on screen.

> Version 1.7 — Sauvegardes compatibles tableur et « tous les N jours »
> plus juste.
>
> • Exporte et importe tes données en CSV aussi bien qu'en JSON. Ouvre
>   une sauvegarde dans Numbers ou Excel, modifie-la, réimporte-la —
>   l'aller-retour ne perd rien, notes comprises. Le format se choisit
>   dans Réglages → Données.
> • Les habitudes réglées sur « tous les N jours » se comptent
>   désormais à partir du dernier jour où tu l'as vraiment faite, et
>   non sur une grille fixe. La faire en avance ne marque plus le jour
>   suivant comme manqué, et les jours faits en avance comptent
>   maintenant dans ton score et dans ta série.
> • Correction d'un plantage qui pouvait survenir en activant ou
>   désactivant le mode développeur alors que des habitudes étaient
>   affichées.

### What's New — 1.8

Drawn from the two user-visible commits since the 1.7 build: #74 (the
week starts where the region starts it, and a days-per-week streak is
counted in the week the user sees) and #73 (widget text under the Clear
and Tinted appearances). #69 and #72 landed in the same range and are
tooling and documentation — invisible from the App Store.

> Version 1.8 — Weeks that start where you do, and widgets that stay
> readable.
>
> • Calendars and week grids now start on the day your region starts
>   its week — Sunday across the Americas and much of Asia, Monday
>   across Europe — instead of always Monday. Kadō follows the First
>   Day of Week you have set in iOS Settings if you have set one, and
>   Settings → Week lets you choose for yourself. Streaks for "days per
>   week" habits are counted over the same week you are looking at.
> • Home Screen widgets stay readable under the Clear and Tinted
>   appearances. The "Today" and "This week" headlines used to
>   disappear into the tile once iOS re-tinted the widget.

> Version 1.8 — Des semaines qui commencent où tu les commences, et des
> widgets qui restent lisibles.
>
> • Les calendriers et les grilles de semaine commencent maintenant le
>   jour où ta région commence la sienne — le dimanche dans les
>   Amériques et une bonne partie de l'Asie, le lundi en Europe — au
>   lieu de toujours démarrer un lundi. Kadō suit le premier jour de la
>   semaine que tu as choisi dans les Réglages d'iOS, et Réglages →
>   Semaine te laisse décider toi-même. Les séries des habitudes
>   « jours par semaine » se comptent sur la semaine que tu as sous les
>   yeux.
> • Les widgets de l'écran d'accueil restent lisibles avec les
>   apparences Claire et Teintée. Les titres « Aujourd'hui » et
>   « Cette semaine » disparaissaient dans la tuile dès qu'iOS
>   reteintait le widget.

### What's New — 1.9

Build 17 was submitted from #78 alone and pulled back; build 18 carries
everything on `main` since 1.8, so the notes cover the whole range —
#78 (the daily completion reward: confetti, the "Daily Progress" Lock
Screen ring, and the negative-habit tally fix), #86 (the confetti in
sage and paper), #89 (the OKLCH habit hues and the secondary-text
contrast lift), #85 (the day's count on Today rows and a haptic tick
per tap), #84 (widgets roll over to the new day on their own), #83 (the
detail screen following value-only edits), and #88 (deleting a History
row from its long-press menu). #79 (the widgets screenshot) changes
nothing a customer sees, so the notes don't mention it.

> Version 1.9 — A little celebration when the day is done, a ring on
> your Lock Screen, and a fresh coat of colour.
>
> • Finish the last habit on your list and Kadō throws confetti — a
>   quick burst from both sides of the screen, in the app's own sage
>   and paper, with "All done for today" on top. It plays wherever you
>   happen to be in the app, and it never gets in the way of a tap.
>   With Reduce Motion on, the confetti stays home and only the
>   caption appears; VoiceOver announces the moment either way.
> • A new "Daily Progress" Lock Screen widget: a ring that closes as
>   today's habits get done, with the Kadō mark at its centre. On a
>   rest day it shows a dash instead of an empty ring.
> • The habit colours have been redrawn so all eight carry the same
>   weight on Kadō's paper — no one hue shouting over the others — and
>   every secondary label, from section headers to footers, is darker
>   and easier to read. Dark Mode gets its own lift of each hue.
> • On Today, counter and timer habits show the day's total between
>   the − and + buttons, so a tap past the target visibly lands. Every
>   tap answers with a small haptic tick; the one that meets the
>   target still gets the firmer one.
> • Widgets turn the page to the new day on their own — at midnight,
>   or at your "Day starts at" hour — without the app having to be
>   opened. They used to keep showing yesterday's ticks until the
>   first habit was logged.
> • A habit's detail screen follows every tap again. Stepping a
>   counter from the calendar popover updated once and then looked
>   stuck while the taps were quietly saved, and the score, streak and
>   history stopped moving with it. The popover's counter and timer
>   now step with the same − and + as the Today row.
> • Long-press an entry under History on a habit's detail screen to
>   delete it. Swiping the row had never done anything.
> • A slip on a "don't" habit no longer counts as done in the day's
>   tally, so the Home Screen widget's count — and now the celebration
>   — only add up habits you actually kept.

> Version 1.9 — Une petite fête quand la journée est bouclée, un
> anneau sur ton écran verrouillé, et un coup de neuf sur les
> couleurs.
>
> • Termine la dernière habitude de ta liste et Kadō lance des
>   confettis — une courte salve depuis les deux côtés de l'écran,
>   dans les tons sauge et papier de l'app, avec « Tout est fait pour
>   aujourd'hui » par-dessus. Ça s'affiche où que tu sois dans l'app,
>   sans jamais bloquer un tap. Avec Réduire les animations, les
>   confettis restent au placard et seule la légende apparaît ;
>   VoiceOver annonce le moment dans les deux cas.
> • Un nouveau widget d'écran verrouillé « Progression du jour » : un
>   anneau qui se referme à mesure que les habitudes du jour sont
>   faites, avec le symbole de Kadō au centre. Un jour de repos, il
>   affiche un tiret plutôt qu'un anneau vide.
> • Les couleurs des habitudes ont été redessinées pour que les huit
>   aient le même poids sur le papier de Kadō — plus une teinte qui
>   crie plus fort que les autres — et tous les textes secondaires,
>   des en-têtes de section aux notes de bas de page, sont plus foncés
>   et plus lisibles. Le mode sombre a ses propres teintes, éclaircies
>   pour l'occasion.
> • Sur Aujourd'hui, les habitudes à compteur et à minuteur affichent
>   le total du jour entre les boutons − et + : un tap au-delà de
>   l'objectif se voit. Chaque tap répond par une petite vibration, et
>   celui qui atteint l'objectif garde la plus franche.
> • Les widgets passent au jour suivant tout seuls — à minuit, ou à
>   l'heure où ta journée commence si tu l'as réglée — sans que l'app
>   ait besoin d'être ouverte. Ils continuaient d'afficher les coches
>   de la veille jusqu'à la première habitude notée.
> • L'écran d'une habitude suit de nouveau chaque tap. Incrémenter un
>   compteur depuis la fenêtre du calendrier ne se mettait à jour
>   qu'une fois puis semblait bloqué, alors que les taps étaient bien
>   enregistrés ; le score, la série et l'historique restaient figés
>   avec lui. Le compteur et le minuteur de cette fenêtre s'ajustent
>   maintenant avec les mêmes − et + que la ligne d'Aujourd'hui.
> • Maintiens une ligne de l'historique d'une habitude pour la
>   supprimer. Le balayage de la ligne n'avait jamais rien fait.
> • Un écart sur une habitude « à éviter » ne compte plus comme fait
>   dans le bilan de la journée : le compteur du widget d'écran
>   d'accueil — et maintenant la fête — n'additionnent que les
>   habitudes que tu as vraiment tenues.

### What's New — 1.10

Build 19 carries everything on `main` since 1.9: #101 (the widget
extension on the app's iOS 18.0 floor — widgets never loaded on iOS 18.0
through 26.3), #96 (pick which habits each Home Screen widget shows),
#102 (Settings › Archived habits, with unarchive and delete), #103 (a
number pad for "Log specific value…"), #94 ("Day starts at" any hour),
#95 (mark a habit completed from the Overview day popover), and #105 (a
pre-start Overview cell no longer silently back-dates the habit). #106
(the Home Screen widget XCUITest) changes nothing a customer sees, so
the notes don't mention it.

> Version 1.10 — Choose what each widget shows, bring archived habits
> back, and type a value instead of tapping your way to it.
>
> • Widgets on iOS 18 and on iOS 26 up to 26.3 are here at last.
>   Kadō's widgets never showed up in the widget gallery on those
>   versions, so if you went looking for them and found nothing, have
>   another look.
> • Each Home Screen widget can now show the habits you choose: long-
>   press it, tap Edit Widget, and pick up to 5 (small and large) or 8
>   (medium), in the order you want them. A widget you've never edited
>   keeps showing every habit due today, the way it always has.
> • Archived habits have a home: Settings › Archived habits lists them
>   all, and from there you can unarchive a habit — history intact —
>   or delete it for good. An archived habit's own screen offers the
>   same two actions.
> • "Log specific value…" now opens a number pad with today's value
>   already selected, so logging 25 push-ups is two keystrokes, not
>   twenty-five taps. Save stays greyed out until the field holds a
>   number in range.
> • "Day starts at" can now be any hour, not just midnight to 6 AM, so
>   if you work nights and sleep through the morning, your day can
>   turn over mid-afternoon.
> • On the Overview, tap a day to mark a habit completed right there
>   in the popover, without opening the habit first.
> • On the Overview, a day before a habit started is no longer a trap.
>   Logging it used to quietly move the habit's start date back and
>   turn every day in between into a miss. Back-dating still works
>   from the habit's own calendar, which now tells you that logging
>   that day makes it the new start date.

> Version 1.10 — Choisis ce que montre chaque widget, retrouve tes
> habitudes archivées, et saisis une valeur au lieu de l'atteindre à
> coups de taps.
>
> • Les widgets arrivent enfin sur iOS 18 et sur iOS 26 jusqu'à 26.3.
>   Sur ces versions, les widgets de Kadō n'apparaissaient jamais dans
>   la galerie : si tu les as cherchés sans les trouver, jette un
>   nouveau coup d'œil.
> • Chaque widget de l'écran d'accueil peut maintenant afficher les
>   habitudes de ton choix : maintiens-le, touche Modifier le widget,
>   puis choisis-en jusqu'à 5 (petit et grand) ou 8 (moyen), dans
>   l'ordre que tu veux. Un widget que tu n'as jamais modifié continue
>   d'afficher toutes les habitudes prévues aujourd'hui, comme avant.
> • Les habitudes archivées ont trouvé leur place : Réglages ›
>   Habitudes archivées les liste toutes, et de là tu peux désarchiver
>   une habitude — avec tout son historique — ou la supprimer pour de
>   bon. L'écran d'une habitude archivée propose les deux mêmes
>   actions.
> • « Saisir une valeur… » ouvre maintenant un pavé numérique avec la
>   valeur du jour déjà sélectionnée : noter 25 pompes, c'est deux
>   touches, pas vingt-cinq taps. Enregistrer reste grisé tant que le
>   champ ne contient pas un nombre valide.
> • « La journée commence à » accepte maintenant n'importe quelle
>   heure, et plus seulement de minuit à 6 h : si tu travailles de
>   nuit et dors le matin, ta journée peut changer en plein après-
>   midi.
> • Dans la Vue d'ensemble, touche un jour pour marquer une habitude
>   comme faite directement dans la fenêtre, sans ouvrir l'habitude.
> • Dans la Vue d'ensemble, un jour antérieur au début d'une habitude
>   n'est plus un piège. Le noter déplaçait discrètement sa date de
>   début et transformait chaque jour intermédiaire en jour manqué.
>   L'antidatage reste possible depuis le calendrier de l'habitude,
>   qui te prévient désormais que noter ce jour en fait la nouvelle
>   date de début.

### What's New — 1.11

Build 21 carries the Supporter pack stack: #115 (habit colour themes,
with Classic bringing back the pre-#89 hues), #116 (the one-time
Supporter pack purchase), #118 (Muted, Vivid, Autumn and Monochrome
sage behind it), #119 (Settings › Appearance), #120 (seven alternate
app icons) and #122 (a one-off card at the bottom of Today announcing
Appearance, in the tip nudge's slot). It also carries #109 (Siri
answers to "Kado"), which landed on `main` after build 19 was uploaded.
Build 20 was the same minus #122 and was never submitted. The listing
gains an eighth screenshot, `08-appearance`: the Appearance screen with
the pack owned. The notes don't mention the Today card: it announces
itself.

The Supporter pack IAP (`dev.scastiel.kado.supporter`) has never been
submitted, so it has to go with this version: attach it to 1.11 under
*In-App Purchases and Subscriptions* on the version page before
submitting, or review sees a pack that can't be bought.

> Version 1.11 — Make Kadō yours: new habit colours, alternate app
> icons, and a Supporter pack to help keep it going.
>
> • Settings › Appearance is a new home for how Kadō looks. Pick the
>   colours your habits wear there: Kadō, as before, or Classic, the
>   brighter system colours from earlier versions. Both are free, the
>   change is instant, and the widgets follow along.
> • The Supporter pack is a one-time purchase that unlocks four more
>   palettes — Muted, Vivid, Autumn and Monochrome sage — and seven
>   alternate app icons: Ura, Sakura and Momiji, plus the gradients
>   Yūyake, Umi, Hotaru and Fuji. Every icon has a light, dark and
>   tinted version. Find it under Settings › Support Kadō.
> • No subscription, no account, and everything Kadō already did stays
>   free. The pack is shared with your Family Sharing group, and
>   Restore purchases brings it back on a new device.
> • Siri now finds Kadō when you say "Kado", without the macron.

> Version 1.11 — Fais de Kadō le tien : de nouvelles couleurs
> d'habitudes, d'autres icônes d'app, et un Pack de soutien pour aider
> Kadō à durer.
>
> • Réglages › Apparence réunit désormais tout ce qui touche à l'allure
>   de Kadō. Choisis-y les couleurs de tes habitudes : Kadō, comme
>   avant, ou Classique, les couleurs système plus vives des premières
>   versions. Les deux sont gratuites, le changement est immédiat, et
>   les widgets suivent.
> • Le Pack de soutien est un achat unique qui débloque quatre palettes
>   de plus — Feutré, Vif, Automne et Sauge monochrome — et sept autres
>   icônes d'app : Ura, Sakura et Momiji, plus les dégradés Yūyake,
>   Umi, Hotaru et Fuji. Chaque icône existe en version claire, sombre
>   et teintée. Tu le trouveras dans Réglages › Soutenir Kadō.
> • Pas d'abonnement, pas de compte, et tout ce que Kadō faisait déjà
>   reste gratuit. Le pack est partagé avec ton groupe Partage
>   familial, et Restaurer les achats le récupère sur un nouvel
>   appareil.
> • Siri trouve maintenant Kadō quand tu dis « Kado », sans le macron.

### What's New — 1.12

Build 22 is a single-fix release: #125 (issue #124, reported by a user
by email), the habit detail screen freezing after the first value-only
save on iOS 27 — #80 again, on the new runtime. The only other change
since build 21 is #123, docs and site. No new screenshots, no IAP to
attach.

> Version 1.12 — A fix for iOS 27.
>
> • On iOS 27, a habit's screen stopped keeping up with your taps.
>   Stepping a counter or timer from the calendar popover, or logging
>   from the screen itself, updated once and then looked stuck — and
>   the score, streak and history froze with it — while every tap was
>   in fact saved. The screen now follows each one again.

> Version 1.12 — Une correction pour iOS 27.
>
> • Sur iOS 27, l'écran d'une habitude ne suivait plus tes taps.
>   Incrémenter un compteur ou un minuteur depuis la fenêtre du
>   calendrier, ou noter depuis l'écran lui-même, ne se mettait à jour
>   qu'une fois puis semblait bloqué — et le score, la série et
>   l'historique restaient figés avec lui — alors que chaque tap était
>   bien enregistré. L'écran suit de nouveau chacun d'eux.

### What's New — 1.13

Build 23 carries two fixes to the day-edit popover's note, both since
build 22: #127 (a contributor's PR), Done under the note not closing
the popover, and #128, a note typed and then dismissed by tapping
outside being dropped — Done was the only path that wrote it. No new
screenshots, no IAP to attach.

> Version 1.13 — Notes that stay put.
>
> • The note on a calendar day now saves however you leave it. Tapping
>   outside the popover used to drop what you had typed; it is kept
>   now.
> • Done, under a day's note, closes the popover instead of leaving it
>   open.

> Version 1.13 — Des notes qui restent.
>
> • La note d'un jour du calendrier est maintenant enregistrée quelle
>   que soit la façon dont tu fermes la fenêtre. Toucher en dehors
>   effaçait ce que tu venais d'écrire ; c'est maintenant conservé.
> • « Fait », sous la note d'un jour, ferme la fenêtre au lieu de la
>   laisser ouverte.

### What's New — 1.16

> Version 1.16 — Your habits stay on the right day.
>
> • Fixed a bug that could shift an entry to a different day when you changed time zones. If you mark a habit as done on Monday in Paris, it stays on Monday when you land in Toronto.
> • For older entries, Kadō saves the date shown in your current time zone when it first loads them after the update.

> Version 1.16 — Tes habitudes restent à la bonne date.
>
> • Un changement de fuseau horaire pouvait décaler une habitude d’un jour dans ton historique. C’est corrigé. Si tu coches une habitude le lundi à Paris, elle reste cochée le lundi à ton arrivée à Toronto.
> • Pour tes anciennes entrées, Kadō enregistre la date affichée dans ton fuseau horaire actuel lors du premier chargement après la mise à jour.

### App Review Information (public submission)
Same contact info as TestFlight. Extra notes:

> Kadō is an offline-first habit tracker with no sign-in or server
> component. All data stays on-device except for optional iCloud
> sync (user-initiated, uses Apple's CloudKit).
>
> No third-party services or SDKs are used.
>
> Source code (MIT license) is available at
> https://github.com/scastiel/kado — reviewers may audit directly.
>
> Testing flow:
> 1. Launch — tap "Get started".
> 2. Create a habit (+ button, pick a name, frequency, icon).
> 3. Complete it on the Today view.
> 4. Explore the habit's Detail screen for the score / calendar.
> 5. Settings → Data → export and reimport to exercise the CSV /
>    JSON flows.

---

## Privacy Nutrition Label

Fill out App Privacy in App Store Connect:

**Data Collection: "We do not collect any data from this app."**

Select the single checkbox at the top of the Data Collection
screen. No further questions appear.

Justification (keep a note in case Apple asks):
- No analytics SDK, no crash reporter, no ad identifier
- CloudKit writes go to the user's own iCloud private database —
  not "collected" in Apple's definition (their container, their
  keys)
- HealthKit data (when v0.3+ ships) is read-only on-device, never
  transmitted

---

## Screenshots and copy — automated

**This document is the prose half of the listing** — the age-rating
answers, the App Review notes, the TestFlight copy, the checklists. The
half a script reads lives in `docs/app-store/`, and it is what actually
ships. See [`docs/app-store/README.md`](app-store/README.md).

```bash
make screenshots     # photograph the app, both languages, both sizes, framed
make frames          # re-wrap the existing captures — new headline, no recapture
make listing-check   # lengths and image sizes, without the network
make listing         # send the copy and the screenshots (needs ASC_ISSUER_ID)
```

Where the two overlap — the description, the keywords, the What's New —
the files under `docs/app-store/metadata/` are what App Store Connect
receives, so a change made here belongs in both.

### Specs
Apple requires the **6.7" iPhone** set and the **13" iPad** set as of
2026. Older sizes auto-scale from the 6.7".

- **6.7" iPhone**: 1290 × 2796 or 1320 × 2868 px. We ship 1320 × 2868
  (iPhone 17 Pro Max), which the App Asset Library places in the
  `IPHONE_DYNAMIC_ISLAND_LARGE_PROFILE` group (the old set API called
  it `APP_IPHONE_67`).
- **13" iPad**: 2064 × 2752 px (iPad Pro 13")
- Minimum **3** screenshots per locale, maximum **10**
- PNG or JPEG, RGB color space, no transparency

The uploader checks every image against the canvas its set requires
before it sends anything: a wrong size is rejected days later, by mail.

### The shots (order matters — first 3 show in Search)
Captured by `KadoUITests/ScreenshotTests`; headlines in
`docs/app-store/captions.json`.

1. `01-today` — the Today list, with a month of seeded history behind
   the scores
2. `02-habit-detail` — score, streak, and the monthly calendar; the
   differentiator
3. `03-widgets` — every widget, assembled from tiles photographed off
   the app's Debug-only gallery rather than off a Home Screen: the
   three Home Screen families and the four Lock Screen widgets on a
   dark card. Third because it is a differentiator and the results
   page shows three.
4. `04-overview` — the habits × days matrix
5. `05-new-habit` — the New Habit sheet, where the flexible schedules
   live
6. `06-settings` — the privacy story: iCloud status, and no account
   anywhere
7. `07-today-dark` — Today in dark mode, on a dark frame

The widgets shot is composed, not captured — see "The widgets shot is
an assembly" in `docs/app-store/README.md`. A real Home Screen would
carry a wallpaper and other apps' icons, and XCUITest cannot add a
widget to one from inside the app anyway.

---

## Privacy Policy draft (`PRIVACY.md` at repo root)

> # Kadō — Privacy Policy
>
> Kadō does not collect any personal data.
>
> ## What Kadō stores
> Your habits, completions, reminders, and settings are stored
> locally on your device using Apple's SwiftData framework.
>
> ## iCloud sync (optional)
> If you enable iCloud sync, your data is replicated across your
> own Apple devices using Apple's CloudKit framework. It is stored
> in your private iCloud container — neither the app's developer
> nor any third party has access to it.
>
> ## HealthKit (optional, future releases)
> If you grant HealthKit permission, Kadō reads activity data to
> auto-complete habits. HealthKit data stays on your device. Kadō
> never writes to HealthKit and never transmits HealthKit data
> anywhere.
>
> ## Third-party services
> Kadō uses no third-party analytics, advertising, or crash
> reporting SDKs.
>
> ## Contact
> Questions? Open an issue at
> https://github.com/scastiel/kado/issues or email
> sebastien@castiel.me.
>
> Last updated: 2026-04-19

---

## Checklist before submitting for Beta App Review

- [ ] Beta App Description (EN + FR) pasted
- [ ] What to Test (EN + FR) pasted
- [ ] Feedback email set
- [ ] Privacy Policy URL reachable (commit `PRIVACY.md` first)
- [ ] Marketing URL reachable
- [ ] App Icon 1024×1024 present in the build
- [ ] Encryption declaration: `ITSAppUsesNonExemptEncryption = NO`
  already in Info.plist ✅
- [ ] Every target's deployment target is iOS 18.0 — `make deployment-check`
  (`make archive` runs it). The widget extension shipped at 26.4 for five
  months while the app said 18.0 (#97): Xcode's "add target" wizard writes
  the SDK's version, and a device below an extension's floor drops it at
  install with no error the user can see — the app runs, the widget
  gallery has no Kadō. Any new target (watch, Live Activity, intents) gets
  the same check the commit it is added.
- [ ] External group created, testers added by email
- [ ] First build uploaded and shows "Ready to Submit"

## Checklist before submitting for App Store Review (v1.0)

All of the above, plus:

- [ ] Name, Subtitle, Description (EN + FR)
- [ ] Keywords (EN + FR)
- [ ] Promotional Text (EN + FR)
- [ ] What's New (EN + FR)
- [ ] Screenshots for 6.7" iPhone and 13" iPad (EN + FR)
- [ ] Primary / Secondary category
- [ ] Age Rating questionnaire
- [ ] App Privacy — "No data collected"
- [ ] Copyright
- [ ] Support / Marketing / Privacy URLs
- [ ] Pricing: Free, Tip Jar IAP configured separately
- [ ] Availability: all territories (default)
- [ ] Export compliance: already handled via Info.plist flag ✅
- [ ] App Review notes filled
