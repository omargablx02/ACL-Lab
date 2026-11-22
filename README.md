<div align="center">

# ACL-Lab

**A small interactive helper for `getfacl` / `setfacl`, built while working through RH134.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)

</div>

---

## What this is

A menu-driven Bash script that wraps the common `getfacl` and `setfacl` operations in plain prompts. It was written as a lab exercise on a Rocky Linux VM while studying Linux file permissions and ACLs.

**Lab use only.** It changes file permissions and ownership metadata. Run it on a disposable VM or on files you can afford to break.

---

## Why a separate repository

I keep the dependency-free scripts in [`Automations_Bash`](https://github.com/omargablx02/Automations_Bash). That repository has a rule: if a script needs a package install, it does not belong there. This one needs the `acl` package, so it lives here instead.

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

## Connect with me

- **GitHub:** [@omargablx02](https://github.com/omargablx02)
- **LinkedIn:** [in/omar-gablx02](https://www.linkedin.com/in/omar-gablx02)
- **Portfolio:** [omargablx02.github.io/portfolio](https://omargablx02.github.io/portfolio/)

## License

MIT. See [LICENSE](./LICENSE).
