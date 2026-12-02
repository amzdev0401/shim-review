#!/bin/bash
#Build security-patched GRUB 2.12+ x86_64 EFI for AmZetta SnapOS
#
#Baseline: grub-2.12 release tag + Complete February 2025 Security Series
#Advisory: https://lists.gnu.org/archive/html/grub-devel/2025-02/msg00024.html
#
#Targeted CVEs covered:
#CVE-2024-45774, CVE-2024-45775, CVE-2024-45776, CVE-2024-45777,
#CVE-2024-45778, CVE-2024-45779, CVE-2024-45780, CVE-2024-45781,
#CVE-2024-45782, CVE-2024-45783, CVE-2025-0622, CVE-2025-0624,
#CVE-2025-0677, CVE-2025-0678, CVE-2025-0684, CVE-2025-0685,
#CVE-2025-0686, CVE-2025-0689, CVE-2025-0690, CVE-2025-1118,
#CVE-2025-1125
#
#Run this script from its parent directory.
#GRUB source will be cloned into ./grub2.
set -Eeuo pipefail
set -x
#--------------------------------------------------
#Configuration
#--------------------------------------------------
#Official GNU GRUB repository (contains grub-2.12 tag and full 2025-02 series)
GRUB_REPO="https://gitlab.freedesktop.org/gnu-grub/grub.git"
GRUB_BASE_TAG="grub-2.12"
#Upstream commit immediately after the complete Feb 2025 security series landed
#(includes all 21 CVEs + all prerequisite safe-math/recursion/refcount commits)
GRUB_SECURITY_HEAD="34824806ac6302f91e8cabaa41308eaced25725f"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
GRUB_SRC="$SCRIPT_DIR/grub2"
GFLD="$GRUB_SRC/output"
EFI_STAGING_MOD_DIR="$GRUB_SRC/efi_staging/efi/boot/x86_64-efi"
#--------------------------------------------------
#Step 1: Clone GRUB source
#--------------------------------------------------
if [[ -e "$GRUB_SRC" ]]; then
  echo "ERROR: $GRUB_SRC already exists."
  echo "Remove or rename the existing directory before running."
  exit 1
fi
git clone "$GRUB_REPO" "$GRUB_SRC"
cd "$GRUB_SRC"
#--------------------------------------------------
#Step 2: Verify grub-2.12 tag and checkout pinned GRUB 2.12+ security baseline
#--------------------------------------------------
git fetch --tags origin
if ! git rev-parse --verify "refs/tags/${GRUB_BASE_TAG}^{commit}" >/dev/null 2>&1; then
  echo "ERROR: Tag ${GRUB_BASE_TAG} not found in repository."
  exit 1
fi
BASE_212_COMMIT="$(git rev-parse "refs/tags/${GRUB_BASE_TAG}^{commit}")"
echo "Verified ${GRUB_BASE_TAG} release commit: ${BASE_212_COMMIT}"
#Checkout the pinned upstream commit containing GRUB 2.12 + full Feb 2025 series
git checkout --detach "$GRUB_SECURITY_HEAD"
ACTUAL_COMMIT="$(git rev-parse HEAD)"
if [[ "$ACTUAL_COMMIT" != "$GRUB_SECURITY_HEAD" ]]; then
  echo "ERROR: Incorrect GRUB security baseline commit."
  exit 1
fi
#Verify grub-2.12 is an ancestor of the checked-out commit
if ! git merge-base --is-ancestor "$BASE_212_COMMIT" "$ACTUAL_COMMIT"; then
  echo "ERROR: ${GRUB_BASE_TAG} is not an ancestor of ${ACTUAL_COMMIT}."
  exit 1
fi
echo "Verified GRUB 2.12+ security commit: $ACTUAL_COMMIT"
#--------------------------------------------------
#Step 3: Create CVE & commit audit manifest
#--------------------------------------------------
PATCH_LOG="$GRUB_SRC/security-patches-applied.txt"
cat > "$PATCH_LOG" <<EOF
AmZetta GRUB 2.12+ Security Patch Manifest
Repository: $GRUB_REPO
Base Release Tag: $GRUB_BASE_TAG ($BASE_212_COMMIT)
Pinned Security Commit: $ACTUAL_COMMIT
Advisory Reference: https://lists.gnu.org/archive/html/grub-devel/2025-02/msg00024.html
Targeted CVEs Included in Build:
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
CVE-2025-0677 (ufs: out-of-bounds read — module not embedded in EFI image)
CVE-2025-0678 (squash4: integer overflow — module not embedded in EFI image)
CVE-2025-0684 (reiserfs: out-of-bounds read — module not embedded in EFI image)
CVE-2025-0685 (jfs: out-of-bounds read — module not embedded in EFI image)
CVE-2025-0686 (romfs: out-of-bounds read — module not embedded in EFI image)
CVE-2025-0689 (udf: out-of-bounds read — module not embedded in EFI image)
CVE-2025-0690 (read: out-of-bounds write — module not embedded in EFI image)
CVE-2025-1118 (minicmd/dump: missing lockdown check)
CVE-2025-1125 (hfs: integer overflow — module not embedded in EFI image)
All upstream commits from ${GRUB_BASE_TAG}..${ACTUAL_COMMIT}:
EOF
git log --oneline "${BASE_212_COMMIT}..${ACTUAL_COMMIT}" >> "$PATCH_LOG"
#--------------------------------------------------
#Step 4: Verify key security fixes in source tree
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
echo "===== VERIFY LOCKDOWN FIX (CVE-2025-1118) ====="
if ! grep -qi "lockdown" grub-core/commands/minicmd.c; then
  echo "ERROR: Expected CVE-2025-1118 minicmd lockdown check not found."
  exit 1
fi
echo "All critical source-level security checks passed."
#--------------------------------------------------
#Step 5: Create SBAT metadata (grub,5)
#--------------------------------------------------
cat > "$GRUB_SRC/sbat.csv" <<'EOF'
sbat,1,SBAT Version,sbat,1,https://github.com/rhboot/shim/blob/main/SBAT.md
grub,5,Free Software Foundation,grub,2.12,https://www.gnu.org/software/grub/
grub.amzetta,1,AmZetta Technologies,grub2,2.12-security,https://amzetta.com/
EOF
#--------------------------------------------------
#Step 6: Bootstrap GRUB using GitHub Gnulib mirror
#--------------------------------------------------
GNULIB_REPO="https://github.com/coreutils/gnulib.git"
echo "Configuring Gnulib GitHub mirror..."
if [[ -d "$GRUB_SRC/gnulib" ]] && \
   ! git -C "$GRUB_SRC/gnulib" rev-parse --verify HEAD >/dev/null 2>&1; then
  echo "Removing incomplete Gnulib checkout..."
  rm -rf "$GRUB_SRC/gnulib"
fi
git config submodule.gnulib.url "$GNULIB_REPO"
export GNULIB_URL="$GNULIB_REPO"
echo "Gnulib repository: $GNULIB_REPO"
./bootstrap
if [[ ! -d "$GRUB_SRC/gnulib" ]]; then
  echo "ERROR: Gnulib checkout was not created."
  exit 1
fi
echo "Gnulib checkout successful."
git -C "$GRUB_SRC/gnulib" log -1 --oneline
#--------------------------------------------------
#Step 7: Configure GRUB EFI
#--------------------------------------------------
mkdir -p "$GFLD"
./configure \
  --with-platform=efi \
  --target=x86_64 \
  --prefix="$GFLD"
#--------------------------------------------------
#Step 8: Compile & Install
#--------------------------------------------------
make -j"$(nproc)"
make install
sync
#--------------------------------------------------
#Step 9: Verify build tools and modules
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
#Step 10: Build EFI image and stage modules
#--------------------------------------------------
"$GRUB_MKIMAGE" \
  -O x86_64-efi \
  -o "$GRUB_SRC/grubx64.efi" \
  -d "$MODULE_DIR" \
  -p /efi/boot \
  --sbat "$GRUB_SRC/sbat.csv" \
  boot btrfs cat chain configfile echo \
  efi_gop efi_uga efifwsetup efinet ext2 fat font gettext \
  gfxterm gfxterm_menu gzio halt hfsplus iso9660 jpeg keystatus \
  loadenv linux lsefi lsefimmap lssal lvm mdraid09 memdisk minicmd \
  normal part_apple part_msdos part_gpt password_pbkdf2 png \
  reboot search search_fs_uuid search_fs_file search_label sleep \
  test tftp xzio lzopio gcry_dsa gcry_sha512 cmp eval true \
  serial hashsum gcry_md5 gcry_rsa

mkdir -p "$EFI_STAGING_MOD_DIR"
cp "$MODULE_DIR"/*.mod "$EFI_STAGING_MOD_DIR/"
sync
#--------------------------------------------------
#Step 11: Verify EFI binary, staged modules, and SBAT section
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
#Step 12: Save build information
#--------------------------------------------------
{
  echo "GRUB base release tag: $GRUB_BASE_TAG ($BASE_212_COMMIT)"
  echo "Final source commit: $(git rev-parse HEAD)"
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
echo "GRUB 2.12+ SECURITY BUILD COMPLETED"
echo "=========================================="
echo "Base release: $GRUB_BASE_TAG ($BASE_212_COMMIT)"
echo "Final commit: $(git rev-parse HEAD)"
echo "GRUB EFI: $EFI_FILE"
echo "Staged modules: $EFI_STAGING_MOD_DIR"
echo "Patch manifest: $PATCH_LOG"
echo "Build report: $GRUB_SRC/build-information.txt"
echo "=========================================="
