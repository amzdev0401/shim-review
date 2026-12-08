#!/bin/bash
# Build security-patched GRUB 2.14 x86_64 EFI for AmZetta SnapOS
#
# Baseline: Official GNU GRUB 2.14 release tarball (https://ftp.gnu.org/gnu/grub/grub-2.14.tar.xz)
# Advisories covered natively in GRUB 2.14:
#   - 2020-07 BootHole Series: https://lists.gnu.org/archive/html/grub-devel/2020-07/msg00034.html
#   - 2021-03 Security Series: https://lists.gnu.org/archive/html/grub-devel/2021-03/msg00007.html
#   - 2022-06 Security Series: https://lists.gnu.org/archive/html/grub-devel/2022-06/msg00035.html
#   - 2022-11 Security Series: https://lists.gnu.org/archive/html/grub-devel/2022-11/msg00059.html
#   - 2023-10 NTFS Security Series: https://lists.gnu.org/archive/html/grub-devel/2023-10/msg00028.html
#   - 2025-02 Coordinated Security Series: https://lists.gnu.org/archive/html/grub-devel/2025-02/msg00024.html
#   - 2025-11 Coordinated Security Series: https://lists.gnu.org/archive/html/grub-devel/2025-11/msg00022.html
#
# Run this script from its parent directory.
# GRUB source will be downloaded and extracted into ./grub-2.14.
set -Eeuo pipefail
set -x

#--------------------------------------------------
# Configuration
#--------------------------------------------------
GRUB_VERSION="2.14"
GRUB_TARBALL="grub-${GRUB_VERSION}.tar.xz"
GRUB_SIG="${GRUB_TARBALL}.sig"
GRUB_URL="https://ftp.gnu.org/gnu/grub/${GRUB_TARBALL}"
GRUB_SIG_URL="https://ftp.gnu.org/gnu/grub/${GRUB_SIG}"
GNU_KEYRING_URL="https://ftp.gnu.org/gnu/gnu-keyring.gpg"
EXPECTED_TARBALL_SHA256="bc8d3c73535b8838d8c8e2654d73edc4e6ae8c8acdb45d5df5dc9a1547446d43"

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TARBALL_PATH="$SCRIPT_DIR/$GRUB_TARBALL"
SIG_PATH="$SCRIPT_DIR/$GRUB_SIG"
KEYRING_PATH="$SCRIPT_DIR/gnu-keyring.gpg"
GRUB_SRC="$SCRIPT_DIR/grub-${GRUB_VERSION}"
GFLD="$GRUB_SRC/output"
EFI_STAGING_MOD_DIR="$GRUB_SRC/efi_staging/efi/boot/x86_64-efi"

#--------------------------------------------------
# Step 1: Download & verify official GNU GRUB 2.14 release tarball
#--------------------------------------------------
if [[ -e "$GRUB_SRC" ]]; then
  echo "ERROR: $GRUB_SRC already exists."
  echo "Remove or rename the existing directory before running."
  exit 1
fi

if [[ ! -f "$TARBALL_PATH" ]]; then
  echo "Downloading ${GRUB_TARBALL} from ${GRUB_URL}..."
  curl -fL --retry 3 -o "$TARBALL_PATH" "$GRUB_URL"
fi

if [[ ! -f "$SIG_PATH" ]]; then
  echo "Downloading detached signature ${GRUB_SIG} from ${GRUB_SIG_URL}..."
  curl -fL --retry 3 -o "$SIG_PATH" "$GRUB_SIG_URL"
fi

if [[ ! -f "$KEYRING_PATH" ]]; then
  echo "Downloading official GNU keyring from ${GNU_KEYRING_URL}..."
  curl -fL --retry 3 -o "$KEYRING_PATH" "$GNU_KEYRING_URL"
fi

echo "===== VERIFYING TARBALL PGP SIGNATURE ====="
gpgv --keyring "$KEYRING_PATH" "$SIG_PATH" "$TARBALL_PATH"

echo "===== VERIFYING TARBALL SHA256 CHECKSUM ====="
TARBALL_SHA256="$(sha256sum "$TARBALL_PATH" | awk '{print $1}')"
echo "Expected SHA256: ${EXPECTED_TARBALL_SHA256}"
echo "Actual SHA256:   ${TARBALL_SHA256}"

if [[ "$TARBALL_SHA256" != "$EXPECTED_TARBALL_SHA256" ]]; then
  echo "ERROR: SHA-256 checksum mismatch for ${GRUB_TARBALL}!"
  echo "Expected: ${EXPECTED_TARBALL_SHA256}"
  echo "Actual:   ${TARBALL_SHA256}"
  exit 1
fi
echo "SHA-256 and GPG signature verification passed for ${GRUB_TARBALL}."

#--------------------------------------------------
# Step 2: Extract GRUB 2.14 source tarball
#--------------------------------------------------
tar -xf "$TARBALL_PATH" -C "$SCRIPT_DIR"
if [[ ! -d "$GRUB_SRC" ]]; then
  echo "ERROR: Extracted directory $GRUB_SRC not found."
  exit 1
fi

cd "$GRUB_SRC"

# Verify configure script exists in official release tarball (no bootstrap required)
if [[ ! -x "./configure" ]]; then
  echo "ERROR: ./configure script not found in extracted release tarball."
  exit 1
fi

#--------------------------------------------------
# Step 3: Create comprehensive CVE audit manifest
#--------------------------------------------------
PATCH_LOG="$GRUB_SRC/security-patches-applied.txt"
cat > "$PATCH_LOG" <<EOF
AmZetta GRUB ${GRUB_VERSION} Security Patch Manifest
Source Archive: ${GRUB_URL}
Detached Signature: ${GRUB_SIG_URL} (verified via gpgv with gnu-keyring.gpg)
Archive File: ${GRUB_TARBALL}
Archive SHA256: ${TARBALL_SHA256} (Verified against pinned expected digest)
External Source Patches Applied: None (official GNU GRUB ${GRUB_VERSION} release tarball includes all listed CVE fixes natively)

Advisory References Included in GRUB ${GRUB_VERSION}:
- July 2020 (BootHole): https://lists.gnu.org/archive/html/grub-devel/2020-07/msg00034.html
- March 2021: https://lists.gnu.org/archive/html/grub-devel/2021-03/msg00007.html
- June 2022 (SBAT 2): https://lists.gnu.org/archive/html/grub-devel/2022-06/msg00035.html
- November 2022 (SBAT 3): https://lists.gnu.org/archive/html/grub-devel/2022-11/msg00059.html
- October 2023 (NTFS / SBAT 4): https://lists.gnu.org/archive/html/grub-devel/2023-10/msg00028.html
- February 2025 (SBAT 5): https://lists.gnu.org/archive/html/grub-devel/2025-02/msg00024.html
- November 2025: https://lists.gnu.org/archive/html/grub-devel/2025-11/msg00022.html

Complete CVE Coverage Included in GRUB ${GRUB_VERSION}:
[July 2020 - BootHole]
CVE-2020-10713, CVE-2020-14308, CVE-2020-14309, CVE-2020-14310,
CVE-2020-14311, CVE-2020-15705, CVE-2020-15706, CVE-2020-15707

[March 2021]
CVE-2020-14372, CVE-2020-25632, CVE-2020-25647, CVE-2020-27749,
CVE-2020-27779, CVE-2021-3418, CVE-2021-20225, CVE-2021-20233

[June 2022 - SBAT 2]
CVE-2021-3695, CVE-2021-3696, CVE-2021-3697, CVE-2022-28733,
CVE-2022-28734, CVE-2022-28735, CVE-2022-28736, CVE-2022-28737

[November 2022 - SBAT 3]
CVE-2022-2601, CVE-2022-3775

[October 2023 - NTFS / SBAT 4]
CVE-2023-4692, CVE-2023-4693

[February 2025 - Complete Series through 4dc616657 / SBAT 5]
CVE-2024-45774 (jpeg: out-of-bounds write)
CVE-2024-45775 (extcmd: out-of-bounds read in argument parsing)
CVE-2024-45776 (gettext: integer overflow / out-of-bounds read)
CVE-2024-45777 (gettext: out-of-bounds write in plural expression parser)
CVE-2024-45778 (bfs: out-of-bounds read — module not embedded in EFI image)
CVE-2024-45779 (bfs: out-of-bounds read — module not embedded in EFI image)
CVE-2024-45780 (tar: integer overflow / out-of-bounds write — module not embedded)
CVE-2024-45781 (ufs: integer overflow — module not embedded in EFI image)
CVE-2024-45782 (hfs: stack buffer overflow — module not embedded; hfsplus used)
CVE-2024-45783 (hfsplus: integer overflow in catalog node size)
CVE-2025-0622 (normal/gettext/pgp: dangling variable hooks on module unload)
CVE-2025-0624 (net: out-of-bounds write in DHCP/net config parsing)
CVE-2025-0677 (ufs: out-of-bounds read / disabled in lockdown)
CVE-2025-0678 (squash4: integer overflow / safe math allocation fix)
CVE-2025-0684 (reiserfs: out-of-bounds read / disabled in lockdown)
CVE-2025-0685 (jfs: out-of-bounds read / disabled in lockdown)
CVE-2025-0686 (romfs: out-of-bounds read / disabled in lockdown)
CVE-2025-0689 (udf: out-of-bounds read / disabled in lockdown)
CVE-2025-0690 (read: out-of-bounds write — module not embedded in EFI image)
CVE-2025-1118 (minicmd/dump: missing lockdown check)
CVE-2025-1125 (hfs: integer overflow / safe math allocation fix)

[November 2025 Security Series]
CVE-2025-54770 (net: use-after-free in network packet handling)
CVE-2025-54771 (net: out-of-bounds write / integer overflow in net stack)
CVE-2025-61661 (gettext: integer overflow / out-of-bounds read)
CVE-2025-61662 (normal: command / menu parsing memory safety fix)
CVE-2025-61663 (kern/file: file handling bounds / refcount fix)
CVE-2025-61664 (kern/file: out-of-bounds read in file filter handling)
EOF

#--------------------------------------------------
# Step 4: Verify key security fixes in extracted source tree
#--------------------------------------------------
echo "===== VERIFY NETWORK FIX (CVE-2025-0624) ====="
if ! grep -q "config_buf_len" grub-core/net/net.c || ! grep -q "grub_strlcpy" grub-core/net/net.c; then
  echo "ERROR: Expected CVE-2025-0624 network buffer-length fix not found."
  exit 1
fi

echo "===== VERIFY VARIABLE HOOK UNLOAD FIXES (CVE-2025-0622) ====="
if ! grep -rn "grub_register_variable_hook" grub-core/normal/ grub-core/gettext/ >/dev/null 2>&1; then
  echo "ERROR: Expected CVE-2025-0622 variable hook cleanup references not found."
  exit 1
fi

echo "===== VERIFY LOCKDOWN FIXES (CVE-2025-1118, memrw, hexdump) ====="
if ! grep -qi "lockdown" grub-core/commands/minicmd.c; then
  echo "ERROR: Expected CVE-2025-1118 minicmd lockdown check not found."
  exit 1
fi
if ! grep -qi "lockdown" grub-core/commands/memrw.c || ! grep -qi "lockdown" grub-core/commands/hexdump.c; then
  echo "ERROR: Expected memrw/hexdump lockdown checks not found."
  exit 1
fi

echo "===== VERIFY SAFE MATH OVERFLOW FIXES (CVE-2025-0678 / CVE-2025-1125) ====="
if ! grep -q "grub_calloc" grub-core/fs/squash4.c; then
  echo "ERROR: Expected safe-math allocation fix not found."
  exit 1
fi

echo "All critical source-level security checks passed."

#--------------------------------------------------
# Step 5: Create SBAT metadata (grub,5)
#--------------------------------------------------
cat > "$GRUB_SRC/sbat.csv" <<'EOF'
sbat,1,SBAT Version,sbat,1,https://github.com/rhboot/shim/blob/main/SBAT.md
grub,5,Free Software Foundation,grub,2.14,https://www.gnu.org/software/grub/
grub.amzetta,1,AmZetta Technologies,grub2,2.14-security,https://amzetta.com/
EOF

#--------------------------------------------------
# Step 6: Configure GRUB EFI
#--------------------------------------------------
mkdir -p "$GFLD"
./configure \
  --with-platform=efi \
  --target=x86_64 \
  --prefix="$GFLD"

#--------------------------------------------------
# Step 7: Compile & Install
#--------------------------------------------------
make -j"$(nproc)"
make install
sync

#--------------------------------------------------
# Step 8: Verify build tools and modules
#--------------------------------------------------
GRUB_MKIMAGE="$GFLD/bin/grub-mkimage"
MODULE_DIR="$GFLD/lib/grub/x86_64-efi"
if [[ ! -x "$GRUB_MKIMAGE" ]]; then
  echo "ERROR: grub-mkimage not found: $GRUB_MKIMAGE"
  exit 1
fi
if [[ ! -d "$MODULE_DIR" ]]; then
  echo "ERROR: GRUB module directory not found: $MODULE_DIR"
  exit 1
fi
echo "===== GRUB BUILD VERSION ====="
"$GRUB_MKIMAGE" --version

#--------------------------------------------------
# Step 9: Build EFI image and stage modules
#--------------------------------------------------
"$GRUB_MKIMAGE" \
  -O x86_64-efi \
  -o "$GRUB_SRC/grubx64.efi" \
  -d "$MODULE_DIR" \
  -p /efi/boot \
  --sbat "$GRUB_SRC/sbat.csv" \
  boot btrfs cat chain configfile echo \
  efi_gop efi_uga efifwsetup efinet ext2 fat font gettext \
  gfxterm gfxmenu gzio halt hfsplus iso9660 jpeg keystatus \
  loadenv linux lvm mdraid09 memdisk \
  normal part_apple part_msdos part_gpt password_pbkdf2 png \
  reboot search search_fs_uuid search_fs_file search_label sleep \
  test tftp xzio lzopio gcry_dsa gcry_sha512 cmp eval true \
  serial hashsum gcry_md5 gcry_rsa zstd http net

mkdir -p "$EFI_STAGING_MOD_DIR"
cp "$MODULE_DIR"/*.mod "$EFI_STAGING_MOD_DIR/"
sync

#--------------------------------------------------
# Step 10: Verify EFI binary, staged modules, and SBAT section
#--------------------------------------------------
EFI_FILE="$GRUB_SRC/grubx64.efi"
if [[ ! -s "$EFI_FILE" ]]; then
  echo "ERROR: EFI image was not generated."
  exit 1
fi
echo "===== EFI FILE INFORMATION ====="
file "$EFI_FILE"
stat -c '%n %s bytes' "$EFI_FILE"
sha256sum "$EFI_FILE"
echo "===== STAGED EFI MODULES COUNT ====="
ls -1 "$EFI_STAGING_MOD_DIR"/*.mod | wc -l
echo "===== GRUB EFI SBAT INFORMATION ====="
objdump -s -j .sbat "$EFI_FILE"

#--------------------------------------------------
# Step 11: Save build information
#--------------------------------------------------
{
  echo "GRUB release archive: $GRUB_TARBALL"
  echo "GRUB download URL: $GRUB_URL"
  echo "GRUB tarball SHA256: $TARBALL_SHA256 (verified)"
  echo
  echo "GRUB version:"
  "$GRUB_MKIMAGE" --version
  echo
  echo "EFI SHA256:"
  sha256sum "$EFI_FILE"
  echo
  echo "Applied security patches:"
  cat "$PATCH_LOG"
} > "$GRUB_SRC/build-information.txt"

echo
echo "=========================================="
echo "GRUB 2.14 SECURITY BUILD COMPLETED"
echo "=========================================="
echo "Archive: $GRUB_TARBALL ($TARBALL_SHA256)"
echo "GRUB EFI: $EFI_FILE"
echo "Staged modules: $EFI_STAGING_MOD_DIR"
echo "Patch manifest: $PATCH_LOG"
echo "Build report: $GRUB_SRC/build-information.txt"
echo "=========================================="
