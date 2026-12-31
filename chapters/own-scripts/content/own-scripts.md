# Scripts of Your Own That Give Nothing Away

**Learning goal:** After this chapter you can write and run a script of your own in such a way that it gives away no secrets, stops at an error, has only the rights it needs and runs code from others only after a check.

**Prerequisites:** Chapters @hardening-servers and @confining-services. For the exercise you need the machine `web` from chapter @lab.

> **Tested with:** All commands ran in December 2026 on Debian 13, not in the lab on Proxmox. The receiver was a small test program on the same machine.

## Fourteen lines from the predecessor

"That has been running for years," the former service provider had said. Jonas opens `/usr/local/bin/report.sh` for the first time. Every night it sends an overview of the server to a portal.

Line 3 contains the password of the portal. In line 6, the script loads a helper program from the internet and runs it at once, as `root`. In line 11, it deletes old reports from a folder whose name is in a variable. Everybody who can sign in to the server may read the file.

Nobody has done any programming here, the service provider would have said. It is only a script. But it has a password, a network and the rights of `root`. An attacker needs no more than that.

This chapter does not turn people who run servers into software developers. It deals with the few dozen lines that every administration writes for itself at some point. How to handle input from strangers is covered in chapter @untrusted-input.

## Where does the password go?

A script that runs alone at night cannot ask anybody. The secret has to be somewhere. What matters is who sees it there:

| Place | Who reads along? |
|---|---|
| in the script itself | everybody who may read the script, plus every backup and every copy |
| in Git | everybody who ever gets the project, even after the line is deleted |
| as an argument of a command | **every** user who is signed in, as long as the command runs |
| in an environment variable | all programs that the script starts, and some error reports |
| in a file with permissions `600` | the owner and `root` |
| as a systemd credential | only this one service, as long as it runs |

![Before, the password is in the script and in the process list. Afterwards, systemd hands it only to the one service](../images/path-of-the-secret.svg)

*Figure: The same report, two ways for the secret.*

The third row surprises most people. On Linux, the list of running programs is visible to everybody, arguments included:

```console {on="web, Debian 13"}
$ ps -eo user,args | grep passwor[d]
root     /bin/sh /usr/local/bin/report.sh --password=secret
```

**Credentials** are the clean way for services. The file belongs to `root`. When the service starts, systemd puts a copy into a folder of its own for it and tells it the path in `$CREDENTIALS_DIRECTORY`. The service itself cannot open the original.

> **A secret that has once been in Git is burned.** The old version stays in the history. Block it at the provider and create a new one. Only then do you clean up.

If you have the choice, do not take a person's password, but a token only for this script, with as few rights as possible and an expiry date. Enter it in your register (section @a-register-of-keys-and-certificates).

## Errors that simply carry on

After an error, a shell carries on with the next line. For a backup or for deleting, that is the worst of all possibilities.

| Without precautions | What happens | Remedy |
|---|---|---|
| `rm -r $TARGTE/old`, mistyped instead of `$TARGET` | the empty variable turns it into `rm -r /old` | `set -u`: unknown variables abort the script |
| `cd /srv/report; rm *`, folder missing | the deleting happens wherever you are | `set -e`: the first error aborts the script |
| `make-backup \| gzip > x.gz` | `make-backup` fails, `gzip` reports success | `set -o pipefail` |
| `ls $file` with "Plan North.pdf" | two files, `Plan` and `North.pdf` | quotation marks: `"$file"` |
| `/tmp/report` as a fixed name | somebody else creates the file first | `mktemp` |
| the job starts while the last run is still busy | two runs write to the same files | `flock` |

The first three rows turn into a header that belongs in every script:

```bash {on="web, Debian 13, Bash"}
#!/bin/bash
set -euo pipefail
```

Not every shell knows `pipefail`, that is why it says `bash` at the top. Even with this header, the shell overlooks some errors, for example in a condition after `if`. So check the result that matters to you yourself.

The last two rows are race conditions (section @attacks-on-programs). First looking whether the name is free and then writing leaves a gap. `mktemp` picks a random name and creates the file in the same step. If the name is already taken, it picks another one. `flock` does the same with the right to run. Start `flock --nonblock ~/report.lock sleep 60` in one window and this in a second one:

```console {on="web, Debian 13"}
$ flock --nonblock ~/report.lock echo "second run"; echo $?
1
```

The second run gives up at once, reports an error and prints nothing else. For services with a timer you do not need this, because systemd does not start a service that is still running a second time.

**ShellCheck** reads a script and finds such places without running it. For the mistyped example, it reports `SC2034`: `TARGET` gets a value, but nobody uses it. That is the clue to the typing error.

## Code from others

The notorious line is `curl https://… | sh`. It runs whatever the foreign server delivers *at this moment*. If that server is taken over, you have the result on your own server at the next run, with the rights of your script. The detour through the supplier from chapter @common-attacks is then one line long.

Look for something better in this order:

1. **Do you need it at all?** Much of it can be done by `curl`, `jq` or the library of Python itself.
2. **A package from the distribution.** It is signed and gets its fixes with the other updates.
3. **A fixed version with a checksum.** You download it once, look into it, note the checksum and put the file next to your script. During setup, you compare:

```console {on="web, Debian 13"}
$ sha256sum -c helper-tool.sha256
helper-tool-2.4.1.tar.gz: OK
```

For Python, the same is built in: `pip install --require-hashes -r requirements.txt` refuses every package whose checksum is not in the list [1].

The third way has a price. Nothing updates itself anymore, and you have to read the vendor's announcements.

What to look at in a foreign library is shown in the chapter ["Libraries, legacy code and open source"](https://github.com/rbe/software-development-book/blob/main/chapters/other-peoples-code/content/other-peoples-code.md) of *Art of Coding*, our book on software development.

**And code from AI?** It is code from others. Read it before you run it, and give the assistant no real secrets. Pay special attention to package names: in a study from 2024, 19.7 percent of the suggested packages did not exist at all [2]. Attackers can register such names themselves. Whoever then installs without checking gets their package. How to work with such an assistant so that you still understand the result is the subject of ["Coding with AI"](https://github.com/rbe/software-development-book/blob/main/chapters/coding-with-ai/content/coding-with-ai.md) in the same book.

## A script with a fence

This is what the nightly report looks like after the cleanup. The header names the purpose and somebody who looks after it:

```bash {on="web, Debian 13, Bash" file="/usr/local/bin/send-report"}
#!/bin/bash
# Sends the disk report to the portal once a day.
# Owner: Jonas. Token expires: 2027-06-30. Started by: send-report.timer
set -euo pipefail

url="${REPORT_URL:?is not set}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

df -h --output=target,pcent > "$tmp/report"
printf 'Authorization: Bearer %s\n' "$(cat "$CREDENTIALS_DIRECTORY/token")" > "$tmp/header"

curl --fail --silent --show-error --max-time 30 \
    -H "@$tmp/header" --data-binary "@$tmp/report" "$url"
```

The token is not in any argument: `printf` is part of the shell and does not appear in the process list, and `curl` reads the header from the file. `--fail` turns an error message from the portal into an error for the script as well.

The rights are assigned by `/etc/systemd/system/send-report.service`:

```ini {on="web, Debian 13, systemd" file="/etc/systemd/system/send-report.service"}
[Unit]
Description=Send the disk report to the portal

[Service]
Type=oneshot
ExecStart=/usr/local/bin/send-report
Environment=REPORT_URL=https://portal.example/upload
LoadCredential=token:/etc/send-report.token
DynamicUser=yes
ProtectHome=yes
CapabilityBoundingSet=
SystemCallFilter=@system-service
```

For every run, `DynamicUser=yes` invents a user that no longer exists afterwards. It may write almost nowhere, and it has `/tmp` to itself. You know the other lines from chapter @confining-services. `/etc/systemd/system/send-report.timer` sets the time:

```ini {on="web, Debian 13, systemd" file="/etc/systemd/system/send-report.timer"}
[Timer]
OnCalendar=*-*-* 02:30
Persistent=true

[Install]
WantedBy=timers.target
```

**Who notices when it does not run?** A failed run is in `systemctl --failed` and in the log. From there it has to get to a person, ideally over the alarm path from chapter @monitoring.

## Exercise: The inherited script

On `web`, you first play the predecessor and then Jonas. Take a snapshot beforehand.

**Part A: Finding (20 minutes).** Save this script as `/usr/local/bin/report.sh` and write down for every line what can go wrong with it. *Do not start it.*

```sh {on="web, Debian 13, sh" file="/usr/local/bin/report.sh"}
#!/bin/sh
TARGET=/srv/reports
PASSWORD=secret
cd $TARGTE
df -h > /tmp/report
curl http://portal.example/helper.sh | sh
curl -u report:$PASSWORD -T /tmp/report http://portal.example/
rm -r $TARGTE/old
echo "Report sent"
```

Compare your list with the one from ShellCheck, which comes with the template of the lab:

```console {on="web, Debian 13"}
# shellcheck /usr/local/bin/report.sh
```

**Part B: The receiver (15 minutes).** So that you have something to send to, save this program as `portal.py` and start it as a normal user with `python3 portal.py`:

```python {on="web, Debian 13, Python" file="portal.py"}
from http.server import BaseHTTPRequestHandler, HTTPServer

class Portal(BaseHTTPRequestHandler):
    def do_POST(self):
        text = self.rfile.read(int(self.headers["Content-Length"])).decode()
        known = self.headers["Authorization"] == "Bearer lab-token"
        print("known sender" if known else "REFUSED", len(text), "characters")
        self.send_response(200 if known else 403)
        self.end_headers()

HTTPServer(("127.0.0.1", 8080), Portal).serve_forever()
```

**Part C: Rewriting (45 minutes).** Create the script, service and timer from section @a-script-with-a-fence. As the address, you use `http://127.0.0.1:8080/`. The token goes into a file that only `root` may read:

```console {on="web, Debian 13"}
# install -m 600 /dev/null /etc/send-report.token
# echo lab-token > /etc/send-report.token
# chmod 755 /usr/local/bin/send-report
# systemctl daemon-reload
# systemctl start send-report.service
# systemctl enable --now send-report.timer
```

**Part D: Breaking it (30 minutes).** Bring about, one after the other: a wrong token, a receiver that has been ended, and a typing error in a variable name. What does `systemctl start` report each time, and what does `journalctl -u send-report` say?

**Part E: Eavesdropping (15 minutes).** In the script, add the line `sleep 20` before `curl` and start the service. Meanwhile, as *another* user, look for the token in `ps -eo args` and try to read `/etc/send-report.token`. Remove the line again.

<details>
<summary>Hints</summary>

**Part A:** Line 3: password in the script. Line 4: `TARGTE` is a typing error. `cd` without a destination changes to the home directory, and nobody notices. Line 5: a fixed name in `/tmp`. Line 6: code from others, loaded without encryption and run at once. Line 7: the password is in the process list and goes over the network unencrypted. Line 8: deletes `/old` because of the typing error. Line 9: always reports success. ShellCheck finds the typing error indirectly through the unused `TARGET`, and also the unchecked `cd` and the missing quotation marks. It says nothing about the password and line 6.

**Part D:** Each time, `systemctl start` reports "Job for send-report.service failed". The log names the reason: with the wrong token `curl: (22) The requested URL returned error: 403`, without a receiver `curl: (7) Failed to connect`, with the typing error `unbound variable` with the line number. If you get another number instead of `403`, a different program is answering on port 8080. In that case, use a free port everywhere.

**Part E:** The process list contains `/usr/local/bin/send-report` and `sleep 20`, but no token. The file answers with `Permission denied`.

</details>

### How to check your solution

- A search for the token finds it only in `/etc/send-report.token` and in the test program.
- All three errors from Part D turn the service red. None of them passes silently.
- There is a name in the header of the script.
- `systemctl list-timers` shows the next run.

## Summary

- A script with a password, a network and rights is a program and deserves the same care.
- Secrets belong in a file of their own or a credential, never in arguments, Git or the script.
- `set -euo pipefail`, quotation marks and `mktemp` prevent the most common accidents.
- Code from others runs only after you have read it, in a fixed version with a checksum. That also applies to suggestions from AI.
- systemd gives the script a user of its own, a fence and a schedule.

### Review questions

1. Why is a password as an argument worse than in a file with permissions `600`?
2. You accidentally saved a token in Git and deleted the line at once. What do you do?
3. A script ends with `mysqldump … | gzip > backup.gz` and has been reporting success for months. What do you check?
4. An assistant suggests a package that you do not know. Which check comes before installing it?

<details>
<summary>Answers</summary>

1. All users who are signed in can see the arguments of running programs. Only its owner and `root` can read the file.
2. Block the token at the provider and create a new one. The old version is still in the history.
3. Whether `pipefail` is set and whether the backup can be restored. Without `pipefail`, only the result of `gzip` counts.
4. Whether the package exists, who publishes it, since when, and whether the distribution offers it itself.

</details>

### New terms

credential, ShellCheck. Short explanations are in the glossary (chapter @glossary).

### What comes next

Your servers are hardened, their services confined, and your scripts keep their secrets. One attack still gets through all of this: somebody with administrator rights who deletes everything, the backups first. Chapter @server-backup builds a backup that survives even that.

## Sources {-}

1. pip: Secure installs, <https://pip.pypa.io/en/stable/topics/secure-installs/>
2. Spracklen et al.: We Have a Package for You! A Comprehensive Analysis of Package Hallucinations by Code Generating LLMs, 2024, <https://arxiv.org/abs/2406.10279v1>
