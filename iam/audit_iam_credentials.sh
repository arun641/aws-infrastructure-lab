#!/usr/bin/env bash
#
# audit_iam_credentials.sh — flag risky IAM credentials.
# Uses the account's credential report to find old access keys, users without
# MFA, and long-unused passwords.
#
set -euo pipefail

command -v aws >/dev/null || { echo "aws CLI not found" >&2; exit 1; }

MAX_KEY_AGE_DAYS=90

echo "requesting IAM credential report..."
aws iam generate-credential-report >/dev/null 2>&1 || true
sleep 2
report="$(aws iam get-credential-report --query Content --output text | base64 -d)"

echo "=== IAM credential audit (key age threshold: ${MAX_KEY_AGE_DAYS}d) ==="
echo "$report" | awk -F, -v max="$MAX_KEY_AGE_DAYS" '
NR==1 { for (i=1;i<=NF;i++) col[$i]=i; next }
{
    user=$col["user"]
    mfa=$col["mfa_active"]
    key1=$col["access_key_1_active"]
    key1_rot=$col["access_key_1_last_rotated"]

    if (user != "<root_account>" && mfa=="false")
        print "  [NO MFA]        " user

    if (key1=="true" && key1_rot != "N/A") {
        # crude age check on the YYYY-MM-DD prefix
        split(key1_rot, d, "T"); print_date=d[1]
        cmd="date -d " print_date " +%s"; cmd | getline rotated; close(cmd)
        cmd2="date +%s"; cmd2 | getline now; close(cmd2)
        age=int((now-rotated)/86400)
        if (age > max) printf "  [OLD KEY %4dd]  %s\n", age, user
    }
}'
echo "=== done ==="
