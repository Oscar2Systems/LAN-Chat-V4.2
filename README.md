# LAN-Chat-V4.2
A serverless Windows batch chat system for local WiFi. The interface has two files that run everything — one is a background process that polls a shared network folder for messages every couple of  seconds while the main window accepts input, so sending and receiving coexist in two consoles. No installation, and no server software required.
╔══════════════════════════════════════════════════════════╗
║         LAN CHAT — Decentralized Batch Chat System       ║
║                  No server. No internet.                 ║
╚══════════════════════════════════════════════════════════╝
-A Oscar2 Build

HOW IT WORKS
────────────
All peers share a common folder on your local WiFi network.
Messages are written as tiny .msg files. Every client polls
the folder every 2 seconds and displays new messages.

No central server. No internet. Pure LAN.

FILES
─────
  setup_host.bat  — Run ONCE on the host machine (as Admin)
  chat.bat        — Run this to start chatting (all users)
  chat_receive.bat — Auto-launched by chat.bat (don't run directly)
  chat_send.bat    — Auto-launched by chat.bat (don't run directly)

QUICK START
───────────
  HOST (one person only):
    1. Run setup_host.bat as Administrator
    2. Note your IP shown (e.g. 192.168.1.50)
    3. Share \\192.168.1.50\LanChat with teammates

  ALL USERS (including host):
    1. Open chat.bat in a text editor
    2. Change line 10:
         set "CHAT_DIR=\\X\LanChat"
       (Use the host's IP to replace X)
    3. Save and double-click chat.bat
    4. Enter your name and start chatting!

  TESTING SOLO (one PC):
    - Run chat.bat without editing anything
    - Choose option 1 (local folder)
    - Open multiple chat.bat windows to simulate peers

CHAT COMMANDS
─────────────
  /who    — List online users
  /clear  — Clear the send window
  /quit   — Leave the chat gracefully

TROUBLESHOOTING
───────────────
  "Can't reach network path"
    → Make sure all devices are on the same WiFi
    → Run setup_host.bat as Administrator
    → Check Windows Firewall allows File & Printer Sharing
    → Try pinging the host: ping X (X must = Host IP)

  Messages not appearing
    → Confirm all users have the same CHAT_DIR path
    → Check that C:\LanChat\msgs\ exists on the host
    → The receive window polls every 2 seconds — wait a moment

  Permission errors
    → Re-run setup_host.bat as Administrator

PRIVACY NOTE
────────────
Messages are stored as plain text files in the shared folder.
Anyone with access to the folder can read all messages.
This is a local-only tool — no data leaves your network.
Anyone with little code knowledge is likely capable of accessing or tampering with the system if they become knowledgeable of it.
I TAKE NO RESPONSIBILITY FOR HOW YOU USE THIS!! DONT BE STUPID!!
────────────────────────────────────────────────────────────
