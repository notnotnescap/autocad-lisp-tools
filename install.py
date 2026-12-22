#!/usr/bin/env python3
"""
install.py — Install AutoCAD LISP Tools

Cross-platform installer (macOS + Windows).
Adds this repo to AutoCAD's support path and deploys the loader.

Usage:
    python install.py                    # auto-detect and install
    python install.py --dry-run          # show what would be done
    python install.py --uninstall        # undo the installation
"""

import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

# ── Repo structure ──────────────────────────────────────────────────────────
REPO_FILES = [
    "acaddoc.lsp",
    "acadUser.pgp",
]
LISP_DIR = "lisp"


def info(msg):
    print(f"  ✓ {msg}")


def warn(msg):
    print(f"  ⚠ {msg}")


def error(msg):
    print(f"  ✗ {msg}")


# ── Platform detection ─────────────────────────────────────────────────────

def get_platform():
    if sys.platform == "darwin":
        return "mac"
    elif sys.platform == "win32":
        return "windows"
    else:
        return sys.platform


def get_repo_root():
    """Return the repo root (the directory containing this script)."""
    return Path(__file__).resolve().parent


# ── AutoCAD Support folder detection ───────────────────────────────────────

def find_acad_support_folders_mac():
    """
    Find all AutoCAD Support folders on macOS by scanning
    ~/Library/Application Support/Autodesk/AutoCAD */R*/roaming/
    """
    home = Path.home()
    base = home / "Library" / "Application Support" / "Autodesk"
    if not base.is_dir():
        return []

    results = []
    for acad_dir in sorted(base.glob("AutoCAD *")):
        for roaming_dir in sorted(acad_dir.glob("R*/roaming")):
            # The main locale-specific Support folder
            locale_dirs = list(roaming_dir.glob("*/Support"))
            # Also the bare roaming/Support folder (loaded on Mac)
            bare_support = roaming_dir / "Support"
            if bare_support.is_dir():
                locale_dirs.append(bare_support)
            for sp in locale_dirs:
                results.append({
                    "path": sp,
                    "version": acad_dir.name,
                    "build": roaming_dir.parent.name,
                })
    return results


def find_acad_support_folders_windows():
    """
    Find all AutoCAD Support folders on Windows by scanning
    %APPDATA%/Autodesk/AutoCAD */R*/<locale>/Support
    """
    appdata = os.environ.get("APPDATA")
    if not appdata:
        return []

    base = Path(appdata) / "Autodesk"
    if not base.is_dir():
        return []

    results = []
    for acad_dir in sorted(base.glob("AutoCAD *")):
        for build_dir in sorted(acad_dir.glob("R*")):
            for locale_dir in sorted(build_dir.glob("*")):
                sp = locale_dir / "Support"
                if sp.is_dir():
                    results.append({
                        "path": sp,
                        "version": acad_dir.name,
                        "build": build_dir.name,
                    })
    return results


def find_acad_support_folders():
    platform = get_platform()
    if platform == "mac":
        return find_acad_support_folders_mac()
    elif platform == "windows":
        return find_acad_support_folders_windows()
    else:
        return []


# ── Support path modification ──────────────────────────────────────────────

def get_acad_support_paths_mac(plist_path):
    """Read the current support file search path from HKCU_V1.plist."""
    try:
        # Convert to XML
        xml_path = Path(tempfile.gettempdir()) / "hkcu_temp.plist"
        subprocess.run(
            ["plutil", "-convert", "xml1", "-o", str(xml_path), str(plist_path)],
            capture_output=True, text=True, check=True
        )
        import plistlib
        with open(xml_path, "rb") as f:
            plist = plistlib.load(f)

        # The ACAD key contains the support paths as a semicolon-separated string
        # Format: GENERAL.ACAD
        for key, value in plist.items():
            if "GENERAL" in key and "ACAD" in key:
                if isinstance(value, str):
                    return value.split(";")
        return None
    except Exception as e:
        warn(f"Could not read support paths from plist: {e}")
        return None


def add_support_path_mac(repo_root, plist_path):
    """Add the repo root to AutoCAD's support file search path on Mac."""
    try:
        # Read current paths
        current = get_acad_support_paths_mac(plist_path)
        if current is None:
            return False

        repo_str = str(repo_root)
        if repo_str in current:
            info(f"Repo already in support path for {plist_path.parent.name}")
            return True

        # Add repo root to the front
        new_paths = [repo_str] + current
        new_value = ";".join(new_paths)

        # Write back to plist
        xml_path = Path(tempfile.gettempdir()) / "hkcu_temp.plist"
        import plistlib
        with open(xml_path, "rb") as f:
            plist = plistlib.load(f)

        for key in plist:
            if "GENERAL" in key and "ACAD" in key:
                plist[key] = new_value
                break

        # Convert XML → binary plist
        bin_path = Path(tempfile.gettempdir()) / "hkcu_bin.plist"
        with open(bin_path, "wb") as f:
            plistlib.dump(plist, f, fmt=plistlib.FMT_BINARY)

        # Copy back to original location
        shutil.copy2(bin_path, plist_path)
        info(f"Added {repo_str} to AutoCAD support path")
        return True
    except Exception as e:
        warn(f"Could not modify support path: {e}")
        return False


def add_support_path_windows(repo_root):
    """Add the repo root to AutoCAD's support file search path on Windows."""
    warn("Support path modification on Windows requires registry access.")
    warn("Please add the repo folder manually via OPTIONS → Files → Support File Search Path.")
    return False


def add_support_path(repo_root, support_folder):
    """Try to add the repo root to AutoCAD's support path."""
    platform = get_platform()
    plist_path = support_folder.parent.parent / "local" / "HKCU_V1.plist"

    if platform == "mac" and plist_path.exists():
        return add_support_path_mac(repo_root, plist_path)
    elif platform == "windows":
        return add_support_path_windows(repo_root)
    else:
        return False


# ── Backup ──────────────────────────────────────────────────────────────────

def backup_file(filepath):
    """Create a .bak timestamped backup of a file."""
    if not filepath.exists():
        return None
    bak = filepath.with_name(filepath.name + ".bak-install-py")
    if not bak.exists():
        shutil.copy2(filepath, bak)
        return bak
    # Already backed up
    return bak


# ── Bootstrap generator ────────────────────────────────────────────────────

def generate_bootstrap(repo_root):
    """Generate the bootstrap acaddoc.lsp that loads the master from the repo."""
    repo_path_str = str(repo_root).replace("\\", "/")
    return f""";; acaddoc.lsp — Bootstrap loader for AutoCAD LISP Tools repo
;; Generated by install.py — do not edit manually.
;; To update, edit the repo's acaddoc.lsp and re-run install.py.

(setq _acad-repo-dir "{repo_path_str}")
(load (strcat _acad-repo-dir "/acaddoc.lsp")
      (strcat "\\n*** ERROR: " _acad-repo-dir "/acaddoc.lsp not found. ***"
              "\\nRun install.py or check the repo path."))
(princ)
"""


# ── Install ────────────────────────────────────────────────────────────────

def install(dry_run=False):
    repo_root = get_repo_root()
    platform = get_platform()

    print(f"\n{'='*60}")
    print(f"  AutoCAD LISP Tools — Installer")
    print(f"  Platform: {platform}")
    print(f"  Repo:     {repo_root}")
    print(f"{'='*60}\n")

    # 1. Find AutoCAD installations
    print("Scanning for AutoCAD installations...")
    folders = find_acad_support_folders()

    if not folders:
        warn("No AutoCAD Support folders found.")
        if platform == "mac":
            print("  Make sure AutoCAD is installed and has been run at least once.")
        elif platform == "windows":
            print("  Make sure AutoCAD is installed. Check %APPDATA%\\Autodesk\\AutoCAD *\\")
        print()
        return False

    for f in folders:
        print(f"  {f['version']} ({f['build']}) → {f['path']}")

    # 2. Validate repo structure
    print("\nChecking repo structure...")
    missing = []
    for fname in REPO_FILES:
        if not (repo_root / fname).exists():
            missing.append(fname)
    lisp_dir = repo_root / LISP_DIR
    if not lisp_dir.is_dir():
        missing.append(f"{LISP_DIR}/")
    lisp_files = list(lisp_dir.glob("*.lsp"))
    if not lisp_files:
        missing.append(f"{LISP_DIR}/*.lsp (no lisp files found)")

    if missing:
        error(f"Missing repo files: {', '.join(missing)}")
        print()
        return False

    info(f"Found {len(lisp_files)} LISP files in {LISP_DIR}/")

    # 3. Install into each AutoCAD installation
    success_count = 0
    for f in folders:
        sp = f["path"]
        print(f"\n── Installing to {f['version']} ({sp.name}) ──")

        # Backup existing
        existing_acaddoc = sp / "acaddoc.lsp"
        existing_pgp = sp / "acadUser.pgp"

        if existing_acaddoc.exists() and not dry_run:
            bak = backup_file(existing_acaddoc)
            if bak:
                info(f"Backed up {existing_acaddoc.name} → {bak.name}")

        # Write bootstrap
        bootstrap = generate_bootstrap(repo_root)
        if dry_run:
            info(f"Would write bootstrap acaddoc.lsp to {sp}")
        else:
            sp.mkdir(parents=True, exist_ok=True)
            with open(sp / "acaddoc.lsp", "w") as fh:
                fh.write(bootstrap)
            info(f"Wrote bootstrap acaddoc.lsp")

        # Copy acadUser.pgp
        src_pgp = repo_root / "acadUser.pgp"
        if src_pgp.exists():
            if existing_pgp.exists() and not dry_run:
                backup_file(existing_pgp)
            if dry_run:
                info(f"Would copy acadUser.pgp to {sp}")
            else:
                shutil.copy2(src_pgp, sp)
                info(f"Copied acadUser.pgp")

        # Add support path
        added = add_support_path(repo_root, sp)
        if added:
            info(f"Added repo to support file search path")

        success_count += 1

    print(f"\n{'─'*60}")
    if dry_run:
        print(f"  Dry-run complete. Would install to {success_count} AutoCAD installation(s).")
    else:
        print(f"  Installed to {success_count} AutoCAD installation(s).")
        print(f"  Restart AutoCAD (or open a new drawing) to load the tools.")
    print(f"{'─'*60}\n")
    return True


# ── Uninstall ──────────────────────────────────────────────────────────────

def uninstall(dry_run=False):
    repo_root = get_repo_root()
    print(f"\n{'='*60}")
    print(f"  AutoCAD LISP Tools — Uninstaller")
    print(f"{'='*60}\n")

    folders = find_acad_support_folders()
    if not folders:
        warn("No AutoCAD installations found.")
        return False

    for f in folders:
        sp = f["path"]
        acaddoc = sp / "acaddoc.lsp"
        bak = sp / "acaddoc.lsp.bak-install-py"

        if not acaddoc.exists():
            continue

        # Check if this acaddoc.lsp was generated by us
        try:
            content = acaddoc.read_text()
            if "_acad-repo-dir" not in content:
                continue  # not our bootstrap
        except Exception:
            continue

        print(f"\n── Restoring {f['version']} ({sp.name}) ──")

        if bak.exists():
            if dry_run:
                info(f"Would restore backed-up acaddoc.lsp")
            else:
                shutil.copy2(bak, acaddoc)
                bak.unlink()
                info(f"Restored original acaddoc.lsp from backup")
        else:
            if dry_run:
                info(f"Would remove generated acaddoc.lsp (no backup)")
            else:
                acaddoc.unlink()
                info(f"Removed generated acaddoc.lsp")

    print(f"\n  Done.")
    return True


# ── Main ───────────────────────────────────────────────────────────────────

def main():
    if "--dry-run" in sys.argv or "--dryrun" in sys.argv:
        install(dry_run=True)
    elif "--uninstall" in sys.argv:
        uninstall("--dry-run" in sys.argv)
    else:
        install()


if __name__ == "__main__":
    main()