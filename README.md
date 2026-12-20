# Private PBX Lab — Asterisk + 2 softphones

A self-contained telephony lab. Two softphones register to your own Asterisk
server and call each other over your LAN. Nothing touches the public phone
network, no carrier, no real phone numbers.

## What's in this folder
- `pjsip.conf`       — the two SIP accounts (extensions 1001 and 1002)
- `extensions.conf`  — the dialplan (dial 1001, 1002, 600 echo test, 500 demo)
- `setup_asterisk.sh`— installs Asterisk + drops the configs in, run inside the VM

## The extensions / passwords
| Extension | Password      | Use in        |
|-----------|---------------|---------------|
| 1001      | CHANGE_ME_1    | Softphone #1  |
| 1002      | CHANGE_ME_2    | Softphone #2  |

## Test numbers you can dial
- `600` — echo test (hear your own voice back; proves audio works)
- `500` — plays a "hello world" recording
- `1001` / `1002` — ring the other extension

---

## HOW FAR CLAUDE GOT (done for you)
1. Wrote `pjsip.conf` with two working PJSIP extensions + UDP transport.
2. Wrote `extensions.conf` dialplan: ext-to-ext calling, echo test, demo.
3. Wrote `setup_asterisk.sh` that installs Asterisk, backs up stock configs,
   installs these configs, enables + restarts the service, and prints the PBX IP.

## WHAT'S LEFT (the handoff point)
These steps need a running machine, so you (or Gemini) finish them:

1. **Make an Ubuntu VM** in VirtualBox (you likely already have VirtualBox from
   the Kali setup). Give it a **Host-only or Bridged** network adapter so the
   softphones can reach it. (NAT alone will block the SIP audio.)
2. **Copy this whole folder into the VM** (shared folder, or just scp/git).
3. Inside the VM run:
   ```
   chmod +x setup_asterisk.sh
   ./setup_asterisk.sh
   ```
   It prints the PBX's IP at the end — write that down.
4. **Install softphones:**
   - On Windows: **MicroSIP** (https://www.microsip.org/)
   - Second one: **Linphone** on your phone, the Kali VM, or a second PC.
5. **Register each softphone:**
   - Server / Domain: the PBX IP from step 3
   - Username: `1001` (phone #1) / `1002` (phone #2)
   - Password: the matching one from the table
   - Port: 5060, transport UDP
6. **Verify** on the PBX: `sudo asterisk -rx "pjsip show endpoints"`
   — both should show **Avail/Not in use**.
7. **Call:** from phone #1 dial `600` (echo test) first, then dial `1002`.

## Troubleshooting
- No audio but call connects → network mode is NAT; switch the VM adapter to
  Host-only/Bridged, or set `external_media_address`/`external_signaling_address`.
- Endpoint shows "Unavailable" → firewall on the VM; `sudo ufw allow 5060/udp`
  and the RTP range `sudo ufw allow 10000:20000/udp`.
