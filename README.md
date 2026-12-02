<div align="center">

# ACL-Lab

**A small interactive helper for `getfacl` / `setfacl`, built while working through RH134.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)

</div>

---

## Case Study: Safer ACL Changes on Linux

### The problem

On a shared Linux directory, a user sometimes needs access to one file or folder without being added to a broad group or given full write access. Reaching for `chmod 777` solves the immediate error, but it creates a much bigger permission problem.

I wanted a small, repeatable way to practise the correct workflow:

1. Read the current ACL.
2. Change only the entry that needs to change.
3. Verify the result.
4. Back up the ACL before making wider changes.

### The goal

Build a menu-driven Bash helper that wraps the common `getfacl` and `setfacl` operations, validates user input, and shows the resulting ACL after every change.

The point was not to replace the native tools. The point was to make the permission model visible and to build safer habits around changing it.

### Environment

- Rocky Linux virtual machine
- Bash
- The `acl` package, which provides `getfacl` and `setfacl`
- Disposable test files and directories

**Lab use only.** This script changes file permissions and ownership metadata. Run it on a disposable VM or on files you can afford to break.

### What I built

A single Bash script with a menu for:

- showing the current ACL with `ls -ld` and `getfacl`
- backing up an ACL to a text file
- copying an ACL from one target to another with `setfacl --set-file=-`
- setting entries for `user`, `group`, `other`, and `mask`
- applying default (`-d`), recursive (`-R`), or both modifiers
- removing all extended entries or one specific entry

The script also checks that `getfacl` and `setfacl` exist before doing anything, and it rejects invalid permission strings such as `xwr`.

### Verification

The checks I used in the lab were:

1. Run `getfacl` on the target before changing anything.
2. Set one entry with `setfacl` for a user, group, or the mask.
3. Run `getfacl` again and confirm the entry and the effective mask.
4. Back up the ACL with `getfacl > backup.txt` before wider changes.
5. Remove extended entries only after the confirmation prompt.

The lab screenshots are kept local. The repository's `.gitignore` excludes the `photo/` directory, so no lab capture is published by accident.

### What I learned

- ACL entries are not the same as the traditional mode bits shown by `ls -l`.
- The `mask` limits the effective permissions of named users, groups, and the group class. A correct entry can still be ineffective if the mask is too restrictive.
- Default ACLs apply only to directories and are inherited by newly created entries.
- `setfacl -b` removes extended ACL entries; it is not a general “reset all permissions” command.
- Recursive ACL changes are easy to apply and easy to regret. A backup and a scratch directory are not optional.
- Input validation matters when a script turns free-form answers into permission changes.

### Limitations

- This is a learning lab, not a production access-control tool.
- It does not manage users, groups, or directory services.
- It does not replace configuration management, auditing, or a proper change process.
- The lab was run on a disposable virtual machine.

---

## Features

| Area | What it covers |
| :--- | :--- |
| **Read** | Show the current ACL with `ls -ld` + `getfacl` |
| **Back up** | Save the ACL of a file to a text file with `getfacl > backup` |
| **Copy** | Apply one file's ACL to another with `setfacl --set-file=-` |
| **Modify** | Set ACL entries for `user`, `group`, `other` and `mask` |
| **Modifiers** | Default (`-d`), recursive (`-R`), or both |
| **Remove** | Drop all extended entries (`-b`) or one entry (`-x`), including `d:u:name` |

### Input validation

- Permissions are checked against the `r`, `w`, `x` positions. Wrong orders such as `xwr` are rejected.
- Two-letter shortcuts expand correctly: `rw → rw-`, `rx → r-x`, `wx → -wx`.
- `-d` is rejected on a regular file, because default ACLs only apply to directories.
- The modifier menu accepts `1–4` only; anything else re-prompts.
- Removing every extended ACL entry asks for confirmation first.

---

## Why a separate repository

I keep the dependency-free scripts in [`Automations_Bash`](https://github.com/omargablx02/Automations_Bash). That repository has a rule: if a script needs a package install, it does not belong there. This one needs the `acl` package, so it lives here instead.

---

## Requirements

- Bash
- The `acl` package, which provides `getfacl` and `setfacl`
- Standard coreutils (`ls`, `touch`, `cat`)

On RHEL-family systems:

```bash
sudo dnf install acl
```

Written for a Rocky Linux / RHEL-family lab virtual machine.

---

## Install and run

```bash
git clone https://github.com/omargablx02/ACL-Lab.git
cd ACL-Lab
chmod +x acl.sh
./acl.sh
```

The script checks for `getfacl` and `setfacl` at startup and exits with an install hint if either is missing. It then lists the current directory so you can pick a target.

---

## Typical flow

```text
1. Run ./acl.sh
2. Choose: getfacl  → show  → pick a test file to inspect
3. Run ./acl.sh again
4. Choose: setfacl  → user  → enter a username → enter r-x → choose modifier 1
5. The script prints the resulting ACL so you can verify the change
```

Always start with `getfacl → show` before changing anything, so you have a baseline to compare against.

---

## Safety notes

- `remove` runs `setfacl -b`, which deletes **all** extended ACL entries on the target. It now asks before doing so.
- `remove-entry` runs `setfacl -x`. Default entries need the `d:` prefix, for example `d:u:ahmed`.
- `-R` applies changes to a whole tree. Test on a scratch directory first.
- Copying an ACL with `--set-file` onto a regular file can fail if the source carries default entries; target a directory in that case.

---

## Repository layout

```text
ACL-Lab/
├── acl.sh              # Main menu-driven script
├── README.md           # Case study and usage notes
├── LICENSE             # MIT
├── .gitignore          # Keeps local lab screenshots out of Git
└── photo/              # Local lab screenshots (ignored, not published)
```

---

## Connect with me

- **GitHub:** [@omargablx02](https://github.com/omargablx02)
- **LinkedIn:** [in/omar-gablx02](https://www.linkedin.com/in/omar-gablx02)
- **Portfolio:** [omargablx02.github.io/portfolio](https://omargablx02.github.io/portfolio/)

## License

MIT. See [LICENSE](./LICENSE).
