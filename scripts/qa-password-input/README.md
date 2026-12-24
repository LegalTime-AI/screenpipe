Windows check that typed and pasted passwords are not stored (made-up data only). Copy this folder to `C:\qa\pw` with an
engine unpacked in `C:\qa\pw\eng\<version>`, run `npm i better-sqlite3` there, then in the desktop session:

    pw.ps1 -Eng 0.5.27 -Run c1 -Browser chrome    # or -Browser edge
    node sum.js

Pass: `whole`, `part` and `pasteSaved` are 0; `notesKept` = `notes` and `notePastesSaved` = `notePastes`.
`keepass.cs` is a stand-in window named KeePass.exe; its text must not be stored either.
