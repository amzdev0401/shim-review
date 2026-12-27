This repo is for review of requests for signing shim. To create a request for review:

- clone this repo (preferably fork it)
- edit the template below
- add the shim.efi to be signed
- add build logs
- add any additional binaries/certificates/SHA256 hashes that may be needed
- commit all of that
- tag it with a tag of the form "myorg-shim-arch-YYYYMMDD"
- push it to GitHub
- file an issue at https://github.com/rhboot/shim-review/issues with a link to your tag
- approval is ready when the "accepted" label is added to your issue

Note that we really only have experience with using GRUB2 or systemd-boot on Linux, so
asking us to endorse anything else for signing is going to require some convincing on
your part.

As of 27 June 2026, shims sent to Microsoft can only be signed by the Microsoft UEFI CA 2023. It is no longer possible to get your shim signed by the "old" Microsoft Corporation UEFI CA 2011 key. Up-to-date information from Microsoft about Secure Boot can be found here: https://support.microsoft.com/en-US/servicing/os/secure-boot/2026/02/updates-and-announcements

New signing requirements have also taken effect, and are available here: https://techcommunity.microsoft.com/blog/hardware-dev-center/updated-microsoft-uefi-signing-requirements/1062916 Please note that undergoing this shim review exempts you from yearly security audits, as long as your shim only hands off to open source boot loaders.

Hint: check the [docs](./docs/) directory in this repo for guidance on submission and getting your shim signed.

Here's the template:

*******************************************************************************
### What organization or people are asking to have this signed?
*******************************************************************************
AmZetta Technologies is a software developer providing secure endpoint solutions for companies and organizations worldwide. https://amzetta.com/products/ztc/

*******************************************************************************
### What's the legal data that proves the organization's genuineness?
The reviewers should be able to easily verify, that your organization is a legal entity, to prevent abuse.
Provide the information, which can prove the genuineness with certainty.
*******************************************************************************
Company/tax register entries or equivalent:  
(a link to the organization entry in your jurisdiction's register will do)  

AmZetta Technologies, LLC is a Georgia limited liability company, established on September 12, 2018.   
The Georgia Secretary of State Corporations Division Control Number is 18110074 and the current annual registration is valid through 2028.  

For more info
https://ecorp.sos.ga.gov/BusinessSearch/BusinessInformation.  
AmZetta's IRS Employer Identification Number (EIN) is 36-4917734
The public details of both your organization and the issuer in the EV certificate used for signing .cab files at Microsoft Hardware Dev Center File Signing Services.  
(**not** the CA certificate embedded in your shim binary)

Example:

```
Issuer: O=MyIssuer, Ltd., CN=MyIssuer EV Code Signing CA
Subject: C=XX, O=MyCompany, Inc., CN=MyCompany, Inc.
```

```
Certificate:
    Data:
        Version: 3 (0x2)
        Serial Number:
            0d:13:82:18:e4:30:35:54:10:56:ea:bb
        Signature Algorithm: sha256WithRSAEncryption
        Issuer: C = BE, O = GlobalSign nv-sa, CN = GlobalSign GCC R45 CodeSigning CA 2020
        Validity
            Not Before: Aug  7 19:58:26 2026 GMT
            Not After : Sep  8 16:43:48 2027 GMT
        Subject: C = US, ST = Georgia, L = Norcross, O = "Amzetta Technologies, LLC", CN = "Amzetta Technologies, LLC"
```

*******************************************************************************
### What product or service is this for?
*******************************************************************************
AmZetta zTC: Thin Client Endpoint Devices for Digital Workspaces, Citrix, Microsoft Hyper-V & WVD, VMware and other VDI and DaaS environments. AmZetta zTC Thin Clients are available in Linux and Windows operating system options and are designed to support all user types from call centers, students, office and remote users, manufacturing and high-end graphics users requiring CAD, HD Video/Audio and more. AmZetta zTC Thin Clients are preinstalled with the SnapOS operating system. The Snap Client Manager (SCM) software manages, monitors, and secures AmZetta zTC Thin Clients and SnapOS deployments from a single intuitive interface. Equip your organization with the agility to adapt without compromising power, compatibility, or security with the AmZetta zTC Thin Client product line. For More info: https://amzetta.com/ztc/

*******************************************************************************
### What's the justification that this really does need to be signed for the whole world to be able to boot it?
*******************************************************************************
AmZetta Technologies customers would like to be able to run and deploy the SnapOS operating system without disabling Secure Boot. The customers are seeking a more secure Thin Client solution and want to utilize secure boot. The AmZetta zTC Thin Clients with SnapOS are deployed in financial, healthcare and government organizations that require secure boot as a main feature for added security.

*******************************************************************************
### Why are you unable to reuse shim from another distro that is already signed?
*******************************************************************************
SnapOS is a customized operating system built from scratch from Ubuntu source code based on product feature requirements.

*******************************************************************************
### Who is the primary contact for security updates, etc.?
The security contacts need to be verified before the shim can be accepted. For subsequent requests, contact verification is only necessary if the security contacts or their PGP keys have changed since the last successful verification.

An authorized reviewer will initiate contact verification by sending each security contact a PGP-encrypted email containing random words.
You will be asked to post the contents of these mails in your `shim-review` issue to prove ownership of the email addresses and PGP keys.
Please upload the PGP keys to a well-known keyserver like keyserver.ubuntu.com and/or include them in the review as an .asc file, and point to them here.

*******************************************************************************
- Name: Loganathan Ranganathan
- Position: Engineering Manager III
- Email address: loganathanr@amzetta.com
- PGP key fingerprint: 2A2CF3A69E739955 PGP Key Fingerprint: 1920 A439 96A8 431B 6113 E95A 2A2C F3A6 9E73 9955, HKP key server: https://keyserver.ubuntu.com
https://keyserver.ubuntu.com/pks/lookup?search=loganathanr%40amzetta.com&fingerprint=on&op=index
(Key should be signed by the other security contacts, pushed to a keyserver like keyserver.ubuntu.com, and preferably have signatures that are reasonably well known in the Linux community.)

*******************************************************************************
### Who is the secondary contact for security updates, etc.?
*******************************************************************************
- Name: Justin Bagby
- Position: Director - Sales
- Email address: Justinb@amzetta.com
- PGP key fingerprint: 52D3D8F74C848F3A PGP Key Fingerprint: 87F2 B43A F046 F217 11CB 22AA 52D3 D8F7 4C84 8F3A, HKP key server: https://keyserver.ubuntu.com
(Key should be signed by the other security contacts, pushed to a keyserver like keyserver.ubuntu.com, and preferably have signatures that are reasonably well known in the Linux community.)

*******************************************************************************
### Were these binaries created from the 16.1 shim release tar?
Please create your shim binaries starting with the 16.1 shim release tar file: https://github.com/rhboot/shim/releases/download/16.1/shim-16.1.tar.bz2

This matches https://github.com/rhboot/shim/releases/tag/16.1 and contains the appropriate gnu-efi source.

Make sure the tarball is correct by verifying your download's checksum
(SHA256, SHA512) with the following ones:

```
46319cd228d8f2c06c744241c0f342412329a7c630436fce7f82cf6936b1d603  shim-16.1.tar.bz2
ca5f80e82f3b80b622028f03ef23105c98ee1b6a25f52a59c823080a3202dd4b9962266489296e99f955eb92e36ce13e0b1d57f688350006bba45f2718f159fb  shim-16.1.tar.bz2
```

Make sure that you've verified that your build process uses that file
as a source of truth (excluding external patches) and its checksum
matches. You can also further validate the release by checking the PGP
signature: there's [a detached
signature](https://github.com/rhboot/shim/releases/download/16.1/shim-16.1.tar.bz2.asc)

The release is signed by the maintainer Peter Jones - his master key
has the fingerprint `B00B48BC731AA8840FED9FB0EED266B70F4FEF10` and the
signing sub-key in the signature here has the fingerprint
`02093E0D19DDE0F7DFFBB53C1FD3F540256A1372`. A copy of his public key
is included here for reference:
[pjones.asc](https://github.com/rhboot/shim-review/blob/main/pjones.asc)

Once you're sure that the tarball you are using is correct and
authentic, please confirm this here with a simple *yes*.

A short guide on verifying public keys and signatures should be available in the [docs](./docs/) directory.
*******************************************************************************
Yes

*******************************************************************************
### URL for a repo that contains the exact code which was built to result in your binary:
Hint: If you attach all the patches and modifications that are being used to your application, you can point to the URL of your application here (*`https://github.com/YOUR_ORGANIZATION/shim-review`*).

You can also point to your custom git servers, where the code is hosted.
*******************************************************************************
https://github.com/amzdev0401/shim-review

*******************************************************************************
### What patches are being applied and why:
Mention all the external patches and build process modifications, which are used during your building process, that make your shim binary be the exact one that you posted as part of this application.
*******************************************************************************
No source patches are applied to `shim-16.1.tar.bz2`. At build time, we supply our vendor certificate (`VENDOR_CERT_FILE=amzetta.der`), vendor SBAT CSV (`VENDOR_SBAT_FILE=data/sbat.amzetta.csv`), and `SBAT_AUTOMATIC_DATE=2025021800` to enforce the `grub,5` automatic SBAT revocation floor.

*******************************************************************************
### Do you have the NX bit set in your shim? If so, is your entire boot stack NX-compatible and what testing have you done to ensure such compatibility?

See https://techcommunity.microsoft.com/t5/hardware-dev-center/nx-exception-for-shim-community/ba-p/3976522 for more details on the signing of shim without NX bit.
*******************************************************************************
No, we're not setting the NX compatibility bit.

*******************************************************************************
### What exact implementation of Secure Boot in GRUB2 do you have? (Either Upstream GRUB2 shim_lock verifier or Downstream RHEL/Fedora/Debian/Canonical-like implementation)
Skip this, if you're not using GRUB2.
*******************************************************************************
Upstream GRUB2 shim_lock verifier

*******************************************************************************
### Do you have fixes for all the following GRUB2 CVEs applied?
**Skip this, if you're not using GRUB2, otherwise make sure these are present and confirm with _yes_.**

* 2020 July - BootHole
  * Details: https://lists.gnu.org/archive/html/grub-devel/2020-07/msg00034.html
  * CVE-2020-10713
  * CVE-2020-14308
  * CVE-2020-14309
  * CVE-2020-14310
  * CVE-2020-14311
  * CVE-2020-15705
  * CVE-2020-15706
  * CVE-2020-15707
* March 2021
  * Details: https://lists.gnu.org/archive/html/grub-devel/2021-03/msg00007.html
  * CVE-2020-14372
  * CVE-2020-25632
  * CVE-2020-25647
  * CVE-2020-27749
  * CVE-2020-27779
  * CVE-2021-3418 (if you are shipping the shim_lock module)
  * CVE-2021-20225
  * CVE-2021-20233
* June 2022
  * Details: https://lists.gnu.org/archive/html/grub-devel/2022-06/msg00035.html, SBAT increase to 2
  * CVE-2021-3695
  * CVE-2021-3696
  * CVE-2021-3697
  * CVE-2022-28733
  * CVE-2022-28734
  * CVE-2022-28735
  * CVE-2022-28736
  * CVE-2022-28737
* November 2022
  * Details: https://lists.gnu.org/archive/html/grub-devel/2022-11/msg00059.html, SBAT increase to 3
  * CVE-2022-2601
  * CVE-2022-3775
* October 2023 - NTFS vulnerabilities
  * Details: https://lists.gnu.org/archive/html/grub-devel/2023-10/msg00028.html, SBAT increase to 4
  * CVE-2023-4693
  * CVE-2023-4692
* February 2025
  * Details: https://lists.gnu.org/archive/html/grub-devel/2025-02/msg00024.html, SBAT increase to 5
  * CVE-2024-45774
  * CVE-2024-45775
  * CVE-2024-45776
  * CVE-2024-45777
  * CVE-2024-45778
  * CVE-2024-45779
  * CVE-2024-45780
  * CVE-2024-45781
  * CVE-2024-45782
  * CVE-2024-45783
  * CVE-2025-0622
  * CVE-2025-0624
  * CVE-2025-0677
  * CVE-2025-0678
  * CVE-2025-0684
  * CVE-2025-0685
  * CVE-2025-0686
  * CVE-2025-0689
  * CVE-2025-0690
  * CVE-2025-1118
  * CVE-2025-1125
*******************************************************************************
Yes. All listed CVEs (2020 BootHole, March 2021, June 2022, November 2022, October 2023, and February 2025) are fixed.

GRUB2 is built directly from the official upstream GNU GRUB 2.14 release tarball (`https://ftp.gnu.org/gnu/grub/grub-2.14.tar.xz`, verified against pinned SHA-256 `bc8d3c73535b8838d8c8e2654d73edc4e6ae8c8acdb45d5df5dc9a1547446d43` and detached GPG signature `grub-2.14.tar.xz.sig`), which natively includes all 2020–2023 CVE fixes, the complete February 2025 security series through commit `4dc616657` (`CVE-2024-45774` through `CVE-2025-1125` and all associated safe-math, lockdown, and overflow hardening commits), and the November 2025 security fixes (`CVE-2025-54770`, `CVE-2025-54771`, and `CVE-2025-61661` through `CVE-2025-61664`).

*******************************************************************************
### If shim is loading GRUB2 bootloader, and if these fixes have been applied, is the upstream global SBAT generation in your GRUB2 binary set to 5?
Skip this, if you're not using GRUB2, otherwise do you have an entry in your GRUB2 binary similar to:  
`grub,5,Free Software Foundation,grub,GRUB_UPSTREAM_VERSION,https://www.gnu.org/software/grub/`?
*******************************************************************************
Yes, as shown below:

```
sbat,1,SBAT Version,sbat,1,https://github.com/rhboot/shim/blob/main/SBAT.md
grub,5,Free Software Foundation,grub,2.14,https://www.gnu.org/software/grub/
grub.amzetta,1,AmZetta Technologies,grub2,2.14-security,https://amzetta.com/
```
*******************************************************************************
### Were old shims hashes provided to Microsoft for verification and to be added to future DBX updates?
### Does your new chain of trust disallow booting old GRUB2 builds affected by the CVEs?
If you had no previous signed shim, say so here. Otherwise a simple _yes_ will do.
*******************************************************************************
Our previous Microsoft-signed bootloader was SHIM 15.8, which fully supports and enforces SBAT revocation metadata (`shim,4` generation).
Because SHIM 15.8 blocks vulnerable second-stage bootloaders via SBAT generation checks (`SbatLevel`) rather than requiring `dbx` binary revocation of the shim itself, no SHIM 15.8 hashes were submitted for `dbx` addition.

Although our new SHIM 16.1 retains our existing end-entity signing certificate (`amzetta.der`), our previous GRUB 2.11 release embedded SBAT generation `grub,4` (`grub,4,Free Software Foundation,grub,2.11,https://www.gnu.org/software/grub/`),
whereas our new GRUB 2.14 release embeds `grub,5` (`grub,5,Free Software Foundation,grub,2.14,https://www.gnu.org/software/grub/`), aligned with the February 2025 GRUB2 CVE revocation level.
Upon booting SHIM 16.1 (or applying OS `SbatLevel` updates), the UEFI `SbatLevel` revocation floor is raised to `grub,5`, blocking both SHIM 16.1 and our previous SHIM 15.8 from loading the vulnerable `grub,4` GRUB 2.11 binary.


*******************************************************************************
### If your boot chain of trust includes a Linux kernel:
### Is upstream commit [1957a85b0032a81e6482ca4aab883643b8dae06e "efi: Restrict efivar_ssdt_load when the kernel is locked down"](https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git/commit/?id=1957a85b0032a81e6482ca4aab883643b8dae06e) applied?
### Is upstream commit [75b0cea7bf307f362057cc778efe89af4c615354 "ACPI: configfs: Disallow loading ACPI tables when locked down"](https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git/commit/?id=75b0cea7bf307f362057cc778efe89af4c615354) applied?
### Is upstream commit [eadb2f47a3ced5c64b23b90fd2a3463f63726066 "lockdown: also lock down previous kgdb use"](https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git/commit/?id=eadb2f47a3ced5c64b23b90fd2a3463f63726066) applied?
Hint: upstream kernels should have all these applied, but if you ship your own heavily-modified older kernel version, that is being maintained separately from upstream, this may not be the case.  
If you are shipping an older kernel, double-check your sources; maybe you do not have all the patches, but ship a configuration, that does not expose the issue(s).
*******************************************************************************
Yes, all three commits are applied. 

SnapOS ships the stock Ubuntu 24.04 LTS GA kernel package `linux-image-6.8.0-155-generic` to compiles its kernel from the Ubuntu 24.04 LTS GA kernel source tree (6.8.0-155.155, supported with Canonical LTS security updates through 2029)".

which includes backports of all three upstream lockdown commits:

* `1957a85b0032a81e6482ca4aab883643b8dae06e`

* `75b0cea7bf307f362057cc778efe89af4c615354`

* `eadb2f47a3ced5c64b23b90fd2a3463f63726066`
   
  without any custom modifications weakening kernel lockdown enforcement.

*******************************************************************************
### How does your signed kernel enforce lockdown when your system runs with Secure Boot enabled?
Hint: If it does not, we are not likely to sign your shim.
*******************************************************************************
SnapOS compiles its `6.8.12-generic` kernel from the Ubuntu 24.04 LTS GA kernel source tree (`6.8.0-155.155`) without custom source modifications weakening lockdown enforcement.

When UEFI Secure Boot is enabled (`SecureBoot=1` and `SetupMode=0`), the kernel automatically enforces `integrity`-mode lockdown through Ubuntu's downstream EFI Secure Boot lockdown patch and the Linux Lockdown LSM:

```
1. Ubuntu Downstream EFI Secure Boot Lockdown Patch (`CONFIG_LOCK_DOWN_IN_EFI_SECURE_BOOT=y`): During early EFI boot, the kernel queries the UEFI `SecureBoot` and `SetupMode` firmware variables and automatically triggers `integrity`-mode lockdown when Secure Boot is active.

2. Early Lockdown LSM Enforcement: With `CONFIG_SECURITY_LOCKDOWN_LSM=y`, `CONFIG_SECURITY_LOCKDOWN_LSM_EARLY=y`, and `lockdown` enabled in `CONFIG_LSM="landlock,lockdown,yama,integrity,apparmor"`, the kernel enters `integrity` lockdown mode before userspace starts.

3. Runtime Lockdown Restrictions: While locked down, the kernel blocks unsigned kernel module loading (`CONFIG_MODULE_SIG=y` and `CONFIG_MODULE_SIG_FORCE=y`, enforced via `LOCKDOWN_MODULE_SIGNATURE`), `kexec` of unsigned kernels (`CONFIG_KEXEC_SIG=y`), `/dev/mem` and `/dev/kmem` access, hibernation (`LOCKDOWN_HIBERNATION`), ACPI table overrides via `configfs` or `efivar_ssdt`, and kernel memory/parameter modification via `debugfs` or `kgdb`.
```
*******************************************************************************
### Do you build your signed kernel with additional local patches? What do they do?
*******************************************************************************
No additional local patches are applied to the Ubuntu 24.04 LTS GA kernel source tree (`6.8.0-155.155`). 
SnapOS compiles its kernel from that source tree without weakening lockdown enforcement and with `CONFIG_MODULE_SIG_FORCE=y` enabled.

*******************************************************************************
### Do you use an ephemeral key for signing kernel modules?
### If not, please describe how you ensure that one kernel build does not load modules built for another kernel.
*******************************************************************************
Yes, Ephemeral key is used for signing kernel modules.

Both in-tree modules and custom in-house developed drivers are signed (SHA-512 / PKCS#7) using the ephemeral key.

The ephemeral key's public certificate is built into the kernel's trusted keyring so CONFIG_MODULE_SIG_FORCE=y and Secure Boot lockdown allow them to load while rejecting unsigned modules.

*******************************************************************************
### If you use vendor_db functionality of providing multiple certificates and/or hashes please briefly describe your certificate setup.
### If there are allow-listed hashes please provide exact binaries for which hashes are created via file sharing service, available in public with anonymous access for verification.
*******************************************************************************
No, we don't use `vendor_db` functionality.

*******************************************************************************
### If you are re-using the CA certificate from your last shim binary, you will need to add the hashes of the previous GRUB2 binaries exposed to the CVEs mentioned earlier to vendor_dbx in shim. Please describe your strategy.
This ensures that your new shim+GRUB2 can no longer chainload those older GRUB2 binaries with issues.

If this is your first application or you're using a new CA certificate, please say so here.
*******************************************************************************

We are reusing our existing end-entity signing certificate (`amzetta.der`, `CA:FALSE`) from our previous Microsoft-signed `x86_64` SHIM 15.8 submission, and `vendor_dbx` is intentionally empty.

Our previous signed GRUB 2.11 binary embedded SBAT generation `grub,4` (`grub,4,Free Software Foundation,grub,2.11,https://www.gnu.org/software/grub/`), whereas our new GRUB 2.14 binary embeds `grub,5` (`grub,5,Free Software Foundation,grub,2.14,https://www.gnu.org/software/grub/`).

For this build, `shimx64.efi` is compiled in `Dockerfile` with `SBAT_AUTOMATIC_DATE=2025021800`:

Its automatic SBAT level is:
```
sbat,1,2025021800
shim,4
grub,5
```
This automatic policy rejects GRUB2 binaries with an upstream `grub` SBAT generation below `5`. The compiled latest policy in `shimx64.efi` is:
```
sbat,1,2025051000
shim,4
grub,5
grub.proxmox,2
```

Upon booting this SHIM 16.1 binary, the UEFI `SbatLevel` floor is automatically raised to `2025021800` (`grub,5`), blocking both SHIM 16.1 and our previous SHIM 15.8 from chainloading the older `grub,4` GRUB 2.11 binary without requiring individual Authenticode hashes in `vendor_dbx`.

*******************************************************************************
### Is the Dockerfile in your repository the recipe for reproducing the building of your shim binary?
A reviewer should always be able to run `make-shim.sh` to get the exact binary you attached in your application.

Hint: Prefer using *frozen* packages for your toolchain, since an update to GCC, binutils, gnu-efi may result in building a shim binary with a different checksum.

If your shim binaries can't be reproduced using the provided Dockerfile, please explain why that's the case, what the differences would be and what build environment (OS and toolchain) is being used to reproduce this build? In this case please write a detailed guide, how to setup this build environment from scratch.
*******************************************************************************
Yes. On Ubuntu 22.04 LTS or newer with Docker, run `make-shim.sh`. To maintain reproducibility across future upstream package updates, the `Dockerfile` pins the `ubuntu:jammy` base image by SHA-256 digest (`sha256:076e7bf82319619f28dd0aa9c02ab34b055ad37100395b4f49a2ffba04fb5e11`) and pulls build dependencies from the pinned `https://snapshot.ubuntu.com/ubuntu/20261210T000000Z` snapshot.


*******************************************************************************
### Which files in this repo are the logs for your build?
This should include logs for creating the buildroots, applying patches, doing the build, creating the archives, etc.
*******************************************************************************
https://github.com/amzdev0401/shim-review/blob/AmZetta-shim-x86_64-20261227/build.log contains all build log.

*******************************************************************************
### What changes were made in the distro's secure boot chain since your SHIM was last signed?
For example, signing new kernel's variants, UKI, systemd-boot, new certs, new CA, etc..

Skip this, if this is your first application for having shim signed.
*******************************************************************************
We have not changed our signing certificate (`amzetta.der`) or chain architecture since our last submission; we have updated SHIM to `16.1`, GRUB2 to upstream `2.14` (`grub,5`), and the compiled from the Ubuntu 24.04 LTS GA `6.8.0-155.155` source tree


*******************************************************************************
### What is the SHA256 hash of your final shim binary?
*******************************************************************************
`74d6d8e5c088d26f90116a788ff19045f351df2fcac0770f04829419d18510e1`

*******************************************************************************
### How do you manage and protect the keys used in your shim?
Describe the security strategy that is used for key protection. This can range from using hardware tokens like HSMs or Smartcards, air-gapped vaults, physical safes to other good practices.
*******************************************************************************
AmZetta Technologies' private key is stored in a Hardware Security Module (YubiHSM). Only authorized engineering personnel have access to build and sign binaries (SHIM, GRUB2, Linux kernel, and SnapOS components).

*******************************************************************************
### Do you use EV certificates as embedded certificates in the shim?
A _yes_ or _no_ will do. There's no penalty for the latter.
*******************************************************************************
No

*******************************************************************************
### Are you embedding a CA certificate in your shim?
A _yes_ or _no_ will do. There's no penalty for the latter. However,
if _yes_: does that certificate include the X509v3 Basic Constraints
to say that it is a CA? See the [docs](./docs/) for more guidance
about this.
*******************************************************************************
No. `amzetta.der` is a self-signed end-entity code-signing certificate (`CA:FALSE`), not a CA certificate.

*******************************************************************************
### What certificates are embedded in your shim, and what are their key types and sizes?
For each certificate embedded in your shim, state whether it is newly
embedded in your shim or reused unchanged from your last accepted shim.
For each certificate in your shim, provide its algorithm
and key size.

Certificates newly embedded in your shim must use an RSA key with a modulus
of at least 4096 bits. Existing vendors reusing a certificate unchanged
are not required to replace it, but are strongly encouraged to replace
smaller RSA keys with 4096-bit or larger keys when they have an
appropriate opportunity to do so.
*******************************************************************************
Reused unchanged embedded certificate, `amzetta.der`, which uses a 2048-bit RSA key:
```
            Public Key Algorithm: rsaEncryption
                Public-Key: (2048 bit)

```

*******************************************************************************
### Do you add a vendor-specific SBAT entry to the SBAT section in each binary that supports SBAT metadata ( GRUB2, fwupd, fwupdate, systemd-boot, systemd-stub, shim + all child shim binaries )?
### Please provide the exact SBAT entries for all binaries you are booting directly through shim.
Hint: The history of SBAT and more information on how it works can be found [here](https://github.com/rhboot/shim/blob/main/SBAT.md). That document is large, so for just some examples check out [SBAT.example.md](https://github.com/rhboot/shim/blob/main/SBAT.example.md)

If you are using a downstream implementation of GRUB2 (e.g. from Fedora or Debian), make sure you have their SBAT entries preserved and that you **append** your own (don't replace theirs) to simplify revocation.

**Remember to post the entries of all the binaries. Apart from your bootloader, you may also be shipping e.g. a firmware updater, which will also have these.**

Hint: run `objcopy --dump-section .sbat=/dev/stdout YOUR_EFI_BINARY` to get these entries. Paste them here. Preferably surround each listing with three backticks (\`\`\`), so they render well.
*******************************************************************************
SHIM:

```
sbat,1,SBAT Version,sbat,1,https://github.com/rhboot/shim/blob/main/SBAT.md
shim,4,UEFI shim,shim,1,https://github.com/rhboot/shim
shim.amzetta,1,AmZetta Technologies,shim,16.1,https://amzetta.com/

```

GRUB:

```
sbat,1,SBAT Version,sbat,1,https://github.com/rhboot/shim/blob/main/SBAT.md
grub,5,Free Software Foundation,grub,2.14,https://www.gnu.org/software/grub/
grub.amzetta,1,AmZetta Technologies,grub2,2.14-security,https://amzetta.com/

```

*******************************************************************************
### If shim is loading GRUB2 bootloader, which modules are built into your signed GRUB2 image?
Skip this, if you're not using GRUB2.

Hint: this is about those modules that are in the binary itself, not the `.mod` files in your filesystem.
*******************************************************************************
Official upstream GNU GRUB `2.14` release tarball (`https://ftp.gnu.org/gnu/grub/grub-2.14.tar.xz`, verified against SHA-256 `bc8d3c73535b8838d8c8e2654d73edc4e6ae8c8acdb45d5df5dc9a1547446d43` and detached GPG signature `grub-2.14.tar.xz.sig`) has been used without source code modification, compiled with only our vendor-specific SBAT entry (`sbat.csv`).

Modules embedded in signed `grubx64.efi`:

```
  boot btrfs cat chain configfile echo
  efi_gop efi_uga efifwsetup efinet ext2 fat font gettext
  gfxterm gfxmenu gzio halt hfsplus iso9660 jpeg keystatus
  loadenv linux lvm mdraid09 memdisk
  normal part_apple part_msdos part_gpt password_pbkdf2 png
  reboot search search_fs_uuid search_fs_file search_label sleep
  test tftp xzio lzopio gcry_dsa gcry_sha512 cmp eval true
  serial hashsum gcry_md5 gcry_rsa zstd http net
```
*******************************************************************************
### If you are using systemd-boot on arm64 or riscv, is the fix for [unverified Devicetree Blob loading](https://github.com/systemd/systemd/security/advisories/GHSA-6m6p-rjcq-334c) included?
*******************************************************************************
N/A

*******************************************************************************
### What is the origin and full version number of your bootloader (GRUB2 or systemd-boot or other)?
*******************************************************************************
Official upstream GNU GRUB `2.14` release tarball (`https://ftp.gnu.org/gnu/grub/grub-2.14.tar.xz`, SHA-256 `bc8d3c73535b8838d8c8e2654d73edc4e6ae8c8acdb45d5df5dc9a1547446d43`).

*******************************************************************************
### If your shim launches any other components apart from your bootloader, please provide further details on what is launched.
Hint: The most common case here will be a firmware updater like fwupd.
*******************************************************************************
SHIM only launches signed GRUB2 (`grubx64.efi`), which in turn boots the signed Linux kernel.

*******************************************************************************
### If your GRUB2 or systemd-boot launches any other binaries that are not the Linux kernel in SecureBoot mode, please provide further details on what is launched and how it enforces Secureboot lockdown.
Skip this, if you're not using GRUB2 or systemd-boot.
*******************************************************************************
GRUB2 only boots the signed SnapOS Linux kernel (`linux-image-6.8.0-155-generic` / `6.8.0-155.155`) in Secure Boot mode and does not launch any other EFI binaries. Kernel signature verification is enforced by GRUB2 via SHIM's `shim_lock` protocol.

*******************************************************************************
### How do the launched components prevent execution of unauthenticated code?
Summarize in one or two sentences, how your secure bootchain works on higher level.
*******************************************************************************
UEFI firmware verifies SHIM 16.1 via the Microsoft UEFI CA, and SHIM verifies GRUB2 (`grubx64.efi`) and the Linux kernel (`vmlinuz-6.8.0-155.155`) against the embedded `amzetta.der` certificate using the `shim_lock` protocol while enforcing SBAT revocation levels (`grub,5`). When Secure Boot is active, the Linux kernel automatically enters `integrity` lockdown mode, enforcing cryptographic signature verification on all kernel modules (`CONFIG_MODULE_SIG=y`) and `kexec` images while blocking unauthorized kernel memory or ACPI modifications.

*******************************************************************************
### Does your shim load any loaders that support loading unsigned kernels (e.g. certain GRUB2 configurations)?
*******************************************************************************
No

*******************************************************************************
### What kernel are you using? Which patches and configuration does it include to enforce Secure Boot?
*******************************************************************************
SnapOS uses a custom-compiled kernel built from the Ubuntu 24.04 LTS GA kernel source tree (`6.8.0-155.155`), without source modifications weakening lockdown enforcement. The kernel image (`vmlinuz`) is signed at the PE/COFF level with AmZetta's vendor key (`amzetta.der`) for verification by our SHIM 16.1 and GRUB 2.14 boot chain.


1. Upstream Lockdown & Security Commits Included:
   Ubuntu's `linux-image-6.8.0-155-generic` (`6.8.0-155.155`) LTS kernel includes backports of all three required upstream lockdown hardening commits:

* `1957a85b0032a81e6482ca4aab883643b8dae06e` (`efi: Restrict efivar_ssdt_load when the kernel is locked down`)

* `75b0cea7bf307f362057cc778efe89af4c615354` (`ACPI: configfs: Disallow loading ACPI tables when locked down`)

* `eadb2f47a3ced5c64b23b90fd2a3463f63726066` (`lockdown: also lock down previous kgdb use`)

2. Kernel Configuration & Trusted Keyrings Enforcing Secure Boot Lockdown:
   Automatic EFI Secure Boot Lockdown:

* `CONFIG_EFI_STUB=y`

* `CONFIG_LOCK_DOWN_IN_EFI_SECURE_BOOT=y` (Ubuntu downstream patch that queries UEFI `SecureBoot=1` and `SetupMode=0` during early EFI boot and automatically enforces `integrity`-mode lockdown)

* `CONFIG_SECURITY=y`

* `CONFIG_SECURITY_LOCKDOWN_LSM=y`

* `CONFIG_SECURITY_LOCKDOWN_LSM_EARLY=y`

* `CONFIG_LOCK_DOWN_KERNEL_FORCE_NONE=y`

* `CONFIG_LSM="landlock,lockdown,yama,integrity,apparmor"`

3. Kernel Module, `kexec`, & Trusted Keyring Enforcement:

* `CONFIG_MODULES=y`

* `CONFIG_MODULE_SIG=y` (enforces module signature verification while locked down via `LOCKDOWN_MODULE_SIGNATURE`)

* `CONFIG_MODULE_SIG_ALL=y` (automatically signs all in-tree modules during the kernel build)

* `CONFIG_MODULE_SIG_FORCE=y` (requires all kernel modules to carry a valid cryptographic signature and unconditionally rejects unsigned modules)

* `CONFIG_MODULE_SIG_SHA512=y`

* `CONFIG_KEXEC_SIG=y` / `CONFIG_KEXEC_BZIMAGE_VERIFY_SIG=y` (prevents booting unsigned kernels via `kexec`)

* `CONFIG_SYSTEM_TRUSTED_KEYRING=y` / `CONFIG_SYSTEM_TRUSTED_KEYS` (includes the public certificate of our ephemeral module-signing key in .builtin_trusted_keys so all signed in-tree modules and custom in-house developed drivers verify cleanly under `CONFIG_MODULE_SIG_FORCE=y` and lockdown)

* `CONFIG_INTEGRITY_PLATFORM_KEYRING=y` (loads `amzetta.der` and UEFI `db` / MOK certificates into `.platform` for `kexec` signature verification)

*******************************************************************************
### What contributions have you made to help us review the applications of other applicants?
The reviewing process is meant to be a peer-review effort and the best way to have your application reviewed faster is to help with reviewing others. We are in most cases volunteers working on this venue in our free time, rather than being employed and paid to review the applications during our business hours. 

A reasonable timeframe of waiting for a review can reach 2-3 months. Helping us is the best way to shorten this period. The more help we get, the faster and the smoother things will go.

For newcomers, the applications labeled as [*easy to review*](https://github.com/rhboot/shim-review/issues?q=is%3Aopen+is%3Aissue+label%3A%22easy+to+review%22) are recommended to start the contribution process.
*******************************************************************************

I have completed only one SHIM review so far: [shim-review issue #327](https://github.com/rhboot/shim-review/issues/327).

I have not yet actively participated in reviewing other applicants' submissions. However, I understand that the SHIM review process depends heavily on community involvement, collaboration, and peer reviews to maintain its integrity and security standards.

I am willing and eager to contribute to reviewing other applicants' submissions, particularly those marked as **"easy to review."** I would welcome the opportunity to support fellow applicants and contribute wherever my knowledge and experience can be helpful.

I sincerely appreciate the time, effort, and dedication of the volunteers who make this review process possible. I look forward to becoming a more active contributor to the SHIM community and supporting the process as part of my submission.
*******************************************************************************
### Add any additional information you think we may need to validate this shim signing application.
*******************************************************************************
N/A

*******************************************************************************
### AI-assisted submission declaration
*******************************************************************************
Did you use generative-AI tools to prepare any material in this submission?
If yes, identify the tools and the material they assisted with.

Confirm that a responsible human has reviewed and understands the entire
submission; is responsible for its correctness, security, reproducibility,
provenance, and license compliance; and will answer review questions directly.

See [docs/ai-assisted-submissions.md](docs/ai-assisted-submissions.md) for the policy.
*******************************************************************************
Yes. The architecture of the boot chain, product design, and all technical decisions in this submission are our own. 
We utilized Gemini (Google) as a development and documentation aid; under our guidance, it assisted with updating the build configurations (including the reproducible Dockerfile), drafting and refining the README.md answers, and troubleshooting the kernel build and signing workflow. 
All AI-generated material was subsequently reviewed and refined by us. 
I, Loganathan Ranganathan, have thoroughly examined the complete submission, fully comprehend it, accept accountability for its accuracy, security, reproducibility, provenance, and license compliance, and will respond to any reviewer inquiries directly.
