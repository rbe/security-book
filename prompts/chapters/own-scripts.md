# Scripts of Your Own That Give Nothing Away

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can write and run a script of your own in such a way
  that it gives away no secrets, stops at an error, has only the rights it needs and runs code
  from others only after a check.
- **Prerequisites:** Chapters @hardening-servers and @confining-services. For the exercise you
  need the machine `web` from chapter @lab.

## Opening scene
A nightly report script left by the former service provider: password in line 3, foreign code
run as `root` in line 6, a mistyped variable in the deletion. "It is only a script."

## Outline and content
- Fourteen lines from the predecessor
- Where does the password go?
  Six places and who reads along. Credentials of systemd. A secret that was in Git is burnt.
- Errors that simply carry on
  `set -euo pipefail`, quotes, `mktemp`, `flock`, ShellCheck. The last two rows are race conditions.
- Code from others
  `curl | sh`, better ways in order, hashes. Code from an AI is foreign code; invented package
  names.
- A script with a fence
  `send-report` with service and timer, printed whole.
- Exercise: The inherited script

## Figures
- `path-of-the-secret.svg`: Before, the password is in the script and in the process list.
  Afterwards, systemd hands it only to the one service Caption: "The same report, two ways for the
  secret."

## Exercise
On `web`: read a bad script without starting it, write it anew, break it in three ways, listen
for the token as another user.

- Part A: Finding (20 minutes)
- Part B: The receiver (15 minutes)
- Part C: Rewriting (45 minutes)
- Part D: Breaking it (30 minutes)
- Part E: Eavesdropping (15 minutes)

## Take care
ShellCheck comes with the template of chapter @lab, so no `apt install` in the lab. A `pgrep` or `grep` for a process is written
as `passwor[d]`, so that it does not find itself.
Not a chapter on secure programming in general. The topic is the few dozen lines an
administrator writes. Handling foreign input stays in chapter @untrusted-input. Nobody starts
the bad script.
Two links to *Art of Coding*: `other-peoples-code` at code from others, `coding-with-ai` at code from AI (rules in `../book.md`).

## Tests
- `debian.sh`: what other users see of a secret, the errors that run on without "set -euo
  pipefail", what flock refuses, what ShellCheck finds in the inherited script, the report with its
  three faults, the unit files. Not covered: the fence and the credentials of systemd itself, the timer. A
  directory made here stands for the one that systemd hands to the service.

## New terms
credential, ShellCheck.

## Sources
- pip: Secure installs, <https://pip.pypa.io/en/stable/topics/secure-installs/>
- Spracklen et al.: We Have a Package for You! A Comprehensive Analysis of Package Hallucinations by Code Generating LLMs, 2024, <https://arxiv.org/abs/2406.10279v1>
