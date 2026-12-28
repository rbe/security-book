# Eigene Skripte, die nichts verraten

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du ein eigenes Skript so schreiben und
  betreiben, dass es keine Geheimnisse verrät, bei einem Fehler anhält, nur die nötigen Rechte
  hat und fremden Code erst nach einer Prüfung ausführt.
- **Prerequisites:** Kapitel @systeme-haerten und @dienste-einsperren. Für die Übung brauchst
  du die Maschine `web` aus Kapitel @labor.

## Opening scene
A nightly report script left by the former service provider: password in line 3, foreign code
run as `root` in line 6, a mistyped variable in the deletion. „Es sei doch nur ein Skript.“

## Outline and content
- Vierzehn Zeilen vom Vorgänger
- Wohin mit dem Passwort?
  Six places and who reads along. Credentials of systemd. A secret that was in Git is burnt.
- Fehler, die einfach weiterlaufen
  `set -euo pipefail`, quotes, `mktemp`, ShellCheck.
- Code von anderen
  `curl | sh`, better ways in order, hashes. Code from an AI is foreign code; invented package
  names.
- Ein Skript mit Zaun
  `send-report` with service and timer, printed whole.
- Übung: Das geerbte Skript

## Figures
- `weg-des-geheimnisses.svg`: Vorher steht das Passwort im Skript und in der Prozessliste,
  nachher reicht systemd es nur dem einen Dienst. Caption: „Derselbe Bericht, zwei Wege für das
  Geheimnis.“

## Exercise
On `web`: read a bad script without starting it, write it anew, break it in three ways, listen
for the token as another user.

- Teil A: Finden (20 Minuten)
- Teil B: Der Empfänger (15 Minuten)
- Teil C: Neu schreiben (45 Minuten)
- Teil D: Kaputt machen (30 Minuten)
- Teil E: Lauschen (15 Minuten)

## Take care
Not a chapter on secure programming in general. The topic is the few dozen lines an
administrator writes. Handling foreign input stays in chapter @fremde-eingaben. Nobody starts
the bad script.

## Tests
- `debian.sh`: what other users see of a secret, the errors that run on without "set -euo
  pipefail", what ShellCheck finds in the inherited script, the report with its three faults,
  the unit files. Not covered: the fence and the credentials of systemd itself, the timer. A
  directory made here stands for the one that systemd hands to the service.

## New terms
Credential (credential), ShellCheck.

## Sources
- pip: Secure installs, <https://pip.pypa.io/en/stable/topics/secure-installs/>
- Spracklen u. a.: We Have a Package for You! A Comprehensive Analysis of Package Hallucinations by Code Generating LLMs, 2024, <https://arxiv.org/abs/2406.10279v1>
