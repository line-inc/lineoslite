# LineOS Lite signing keys - backup plan

LineOS Lite packages and the `lineos` repository index are signed (RSA,
apk-tools). Every LineOS Lite system trusts **two** public keys, installed by
the `lineos-lite-keys` package into `/etc/apk/keys/`:

| Key | Use | Where the private key is |
|---|---|---|
| `lineos-lite.rsa` | signs every package (CI) | GitHub secret `LINEOS_LITE_SIGNING_KEY`, Line Inc. offline backup |
| `lineos-lite-backup.rsa` | emergency only | **offline only** (never on GitHub, never on a build machine) |

The private keys are **never** committed to this repository.

## Keep the backups safe

Store both private keys in at least two offline places, for example:

1. an encrypted USB stick kept at Line Inc.
2. a password manager (as a file attachment) or a second encrypted USB stick
   kept somewhere else

Check once a year that both copies still open and still match the public
keys (`openssl rsa -in KEY -pubout | diff - lineos/lineos-lite-keys/KEY.pub`).

## If the main key is lost (no copy left)

Users keep working, because they already trust the backup key.

1. Make a new key pair: `openssl genrsa -out lineos-lite-2.rsa 4096` and
   `openssl rsa -in lineos-lite-2.rsa -pubout -out lineos-lite-2.rsa.pub`.
2. Add `lineos-lite-2.rsa.pub` to `lineos/lineos-lite-keys` (APKBUILD
   `source` and `package()`), keep the other public keys.
3. Put the **backup** private key into the GitHub secret
   `LINEOS_LITE_SIGNING_KEY` and change `KEYNAME` in
   `lineos-lite/build-packages.sh` to `lineos-lite-backup.rsa`; push. Users
   receive the new `lineos-lite-keys` signed with a key they trust.
4. After a few weeks, switch the secret and `KEYNAME` to the new key, and make
   a new backup key the same way (steps 1-2).

## If the main key leaked

As above, and in step 2 also **remove** `lineos-lite.rsa.pub` from
`lineos-lite-keys` (and add a `post-upgrade` line that deletes
`/etc/apk/keys/lineos-lite.rsa.pub`), so packages signed with the leaked key
are refused from then on. Rebuild the ISO.

## If the backup key is lost or leaked

Make a new backup key (steps 1-2 with the name `lineos-lite-backup-2`),
publish it with a normal update, remove the old backup public key.
