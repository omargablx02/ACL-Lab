#!/bin/bash
#===========================================================
#  acl.sh - Manage ACL Permissions (getfacl / setfacl)
#  RH134 Level 2 - Linux Administrator II
#===========================================================

set -eo pipefail

# ---------- Colors ----------
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

SEP="---------------------------------------"

# ---------- Helpers ----------
ok()    { echo -e "${GREEN}[  OK  ]${NC} $1"; }
info()  { echo -e "${YELLOW}[ INFO ]${NC} $1"; }
err()   { echo -e "${RED}[ERROR]${NC} $1"; }

# ---------- Prerequisites ----------
for tool in getfacl setfacl; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        err "ACL tools not installed. Install with: sudo dnf install acl"
        exit 1
    fi
done

# ---------- Read a valid permission (rwx / r-x / rw ...) ----------
read_perms() {
    local p
    while true; do
        read -r -p "Enter Permission (e.g. rwx, r-x, rw, rx, --x): " p
        # Expand the two-letter shortcuts into the correct r, w, x positions.
        case "$p" in
            rw) p='rw-' ;;
            rx) p='r-x' ;;
            wx) p='-wx' ;;
        esac
        if [[ "$p" =~ ^[r-][w-][x-]$ ]]; then
            PERMS="$p"
            return 0
        fi
        err "Invalid permission. Use r/w/x or - in r, w, x order (e.g. r-x)."
    done
}

# ---------- Display current ACL ----------
show_info() {
    echo "$SEP"
    ls -ld "$1"
    echo "$SEP"
    getfacl "$1"
}

# ---------- Ask for setfacl modifiers (-d / -R / -d -R) ----------
ask_modifiers() {
    MODS=()
    echo ""
    echo -e "${CYAN}Modifiers:${NC}"
    echo "  1) Normal (no modifier)"
    echo "  2) Default   (-d)       [directories only]"
    echo "  3) Recursive (-R)"
    echo "  4) Both      (-d -R)    [directories only]"

    while true; do
        read -r -p "Choose [1-4]: " mod_choice
        case "$mod_choice" in
            1) break ;;
            2) MODS=(-d); break ;;
            3) MODS=(-R); break ;;
            4) MODS=(-d -R); break ;;
            *) err "Choose 1, 2, 3 or 4." ;;
        esac
    done

    if [[ "${MODS[*]:-}" == *-d* && ! -d "$file" ]]; then
        err "Default ACL (-d) works on directories only."
        return 1
    fi
}

# ---------- Main ----------
echo -e "${CYAN}$SEP${NC}"
echo -e "${CYAN}  ACL Manager - RH134 Level 2${NC}"
echo -e "${CYAN}$SEP${NC}"
echo -e "${GREEN}$(ls -1A)${NC}"
echo -e "${GREEN}$SEP${NC}"

read -r -p "Enter Command (getfacl,setfacl): " cmd

case "$cmd" in
    getfacl|setfacl) ;;
    *)
        err "Invalid command. Use 'getfacl' or 'setfacl'."
        exit 1
        ;;
esac

read -r -e -p "Enter File/Directory Name: " file

if [[ ! -d "$file" && ! -f "$file" ]]; then
    err "'$file' not found."
    exit 1
fi

info "Command: $cmd | Target: $file"
echo "$SEP"

case "$cmd" in

    # ======================== GETFACL ========================
    getfacl)
        read -r -p "show | backup | --set-file : " mode
        case "$mode" in
            show)
                ok "Showing ACL for '$file'"
                show_info "$file"
                ;;
            backup)
                read -r -p "Backup file name (e.g. backup.txt): " bks
                if [[ -z "$bks" ]]; then
                    err "Backup file name cannot be empty."
                    break
                fi
                if [[ -e "$bks" ]]; then
                    read -r -p "'$bks' exists. Overwrite? (y/n): " ans
                    if [[ "$ans" != "y" && "$ans" != "Y" ]]; then
                        info "Cancelled."
                        break
                    fi
                fi
                if getfacl "$file" > "$bks"; then
                    ok "ACL backed up to '$bks'"
                    echo "$SEP"
                    cat "$bks"
                else
                    err "Failed to backup ACL"
                fi
                ;;
            --set-file)
                read -r -e -p "Enter target file (copy ACL to): " acl_file
                if [[ ! -f "$acl_file" ]]; then
                    read -r -p "'$acl_file' does not exist. Create it? (y/n): " create
                    if [[ "$create" == "y" || "$create" == "Y" ]]; then
                        if touch "$acl_file"; then
                            ok "Created '$acl_file'"
                        else
                            err "Could not create '$acl_file'."
                            break
                        fi
                    else
                        info "Cancelled."
                        break
                    fi
                fi
                # getfacl comments are ignored by setfacl --set-file;
                # default ACL entries need a directory target.
                if getfacl "$file" | setfacl --set-file=- "$acl_file"; then
                    ok "ACL copied from '$file' to '$acl_file'"
                    show_info "$acl_file"
                else
                    err "Failed to copy ACL (check target type / permissions)"
                fi
                ;;
            *)
                err "Bad choice. Use: show, backup, or --set-file"
                ;;
        esac
        ;;

    # ======================== SETFACL ========================
    setfacl)
        read -r -p "user | group | other | mask | remove | remove-entry : " target
        case "$target" in
            user)
                read -r -p "Username Or UID: " name
                read_perms
                ask_modifiers || break
                if setfacl "${MODS[@]}" -m "u:$name:$PERMS" "$file"; then
                    ok "ACL set: user '$name' -> $PERMS"
                else
                    err "Failed to set ACL. Check permissions / target type."
                fi
                ;;
            group)
                read -r -p "Group Name Or GID: " name
                read_perms
                ask_modifiers || break
                if setfacl "${MODS[@]}" -m "g:$name:$PERMS" "$file"; then
                    ok "ACL set: group '$name' -> $PERMS"
                else
                    err "Failed to set ACL. Check permissions / target type."
                fi
                ;;
            other)
                read_perms
                ask_modifiers || break
                if setfacl "${MODS[@]}" -m "o::$PERMS" "$file"; then
                    ok "ACL set: other -> $PERMS"
                else
                    err "Failed to set ACL"
                fi
                ;;
            mask)
                read_perms
                ask_modifiers || break
                if setfacl "${MODS[@]}" -m "m::$PERMS" "$file"; then
                    ok "ACL set: mask -> $PERMS"
                else
                    err "Failed to set ACL"
                fi
                ;;
            remove)
                read -r -p "Remove ALL extended ACL entries from '$file'? (y/n): " ans
                if [[ "$ans" != "y" && "$ans" != "Y" ]]; then
                    info "Cancelled."
                    break
                fi
                if setfacl -b "$file"; then
                    ok "All ACL entries removed from '$file'"
                else
                    err "Failed to remove ACL"
                fi
                ;;
            remove-entry)
                echo "  Remove specific entry as:"
                echo "    user        -> u:ahmed"
                echo "    group       -> g:devs"
                echo "    default user -> d:u:ahmed"
                read -r -p "Type entry (e.g. u:ahmed, g:devs, d:u:ahmed): " entry
                if setfacl -x "$entry" "$file"; then
                    ok "ACL entry '$entry' removed from '$file'"
                else
                    err "Failed to remove entry. Check entry format."
                fi
                ;;
            *)
                err "Bad choice."
                ;;
        esac
        echo ""
        show_info "$file"
        ;;

    # ======================== FALLBACK ========================
    *)
        err "Invalid command."
        exit 1
        ;;
esac

echo ""
ok "Done."
