# New app: Fogfront

(Titel des Merge Requests ist die Zeile oben, ab hier der Text.)

---

## Abstract for new app inclusion

### Please introduce the functions and usage of your app in summary, and also attach some screenshots.

Fogfront is a turn-based strategy game in the tradition of the classic *Empire*: explore an unknown map, capture cities, let them build armies, ships and aircraft. It can be played alone against the computer, by two to four players on one device, or online, live or one turn a day, without an account. There are four sets of rules, a guided game for each of them, and a manual in the app. English and German.

Screenshots: https://github.com/chrbayer/Fogfront/tree/main/fastlane/metadata/android/en-US/images/phoneScreenshots

### Please elaborate why you wrote this app. Please highlight the unique functions it provides over other similar apps in F-Droid.

I wanted to play this kind of game on the phone and with friends, also when we are not online at the same time. Several people can play one game asynchronously, the server for that is free software too (AGPL-3.0, in the same repository) and can be hosted by anybody with one container. The app suggests a public server and lets the user enter any other.

### Things to know

- I am the author. I already maintain `com.chrbayer.mathe_trainer` on F-Droid. The repository of Fogfront has been public since 28 December 2026 only; the inclusion policy makes an exception from the six months for authors of other apps.
- Reproducible build with one APK per ABI, set up like in `com.chrbayer.mathe_trainer`.
- No Google services, no advertising, no tracking. Notifications use UnifiedPush or a periodic check. Playing alone needs no network.
- The app was written with the help of an AI assistant (Claude).
- The title music was generated with Stable Audio 3 Medium by Stability AI, see README. All other sounds and pictures are computed by programs in the repository. If the music is a problem, I can replace it.
- `usesCleartextTraffic` is set for servers in the own network without a certificate. The public server uses https.

## Checklist

(Die Liste aus der Vorlage übernehmen und selbst abhaken. Vor dem Absenden prüfen: Abspaltung öffentlich, Zweig nicht geschützt, Pipeline grün.)
