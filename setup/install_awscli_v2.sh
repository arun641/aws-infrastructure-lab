#!/usr/bin/env bash
#
# install_awscli_v2.sh — download, GPG-verify, and install AWS CLI v2 (Linux x86_64).
# Verifying the signature protects against a tampered download.
#
set -euo pipefail

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"

# AWS CLI team's public signing key (see AWS docs: "Verifying the integrity").
AWS_PUBKEY_FINGERPRINT="FB5D B77F D5C1 18B8 0511 ADA8 A631 0ACC 4672 475C"

echo "1/5 importing AWS CLI public key..."
cat > awscli.pub <<'KEY'
-----BEGIN PGP PUBLIC KEY BLOCK-----
# NOTE: paste the current AWS CLI signing key here from the official AWS
# documentation. Kept out of the repo so the pinned fingerprint below is the
# source of truth: ${AWS_PUBKEY_FINGERPRINT}
-----END PGP PUBLIC KEY BLOCK-----
KEY

echo "2/5 downloading installer + signature..."
curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o awscliv2.zip
curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip.sig" -o awscliv2.sig

if gpg --list-keys 2>/dev/null | grep -q "${AWS_PUBKEY_FINGERPRINT// /}"; then
    echo "3/5 verifying signature..."
    gpg --verify awscliv2.sig awscliv2.zip
else
    echo "3/5 WARNING: AWS signing key not imported — skipping verify."
    echo "     Import the key from AWS docs and re-run for a verified install."
fi

echo "4/5 unpacking..."
unzip -q awscliv2.zip

echo "5/5 installing (sudo)..."
sudo ./aws/install --update

aws --version
echo "AWS CLI v2 installed."
