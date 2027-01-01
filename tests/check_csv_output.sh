#!/usr/bin/env bash
# Runs the playbook against localhost and checks the CSV it writes.
# Usage: tests/check_csv_output.sh
set -euo pipefail

cd "$(dirname "$0")/.."
CSV=/tmp/vmpwc.csv
rm -f "$CSV"

echo "first run"
ansible-playbook -i localhost, -c local playbooks/vm_info_to_csv.yml >/dev/null

if [[ ! -s "$CSV" ]]; then
  echo "FAIL: $CSV was not written" >&2
  exit 1
fi

echo "output:"
cat "$CSV"

lines=$(wc -l <"$CSV")
if [[ "$lines" -ne 1 ]]; then
  echo "FAIL: expected 1 line after the first run, got $lines" >&2
  exit 1
fi

# there's no header row, so the first line is already a host
IFS=, read -r host ip cpu ram <"$CSV"
cols=$(awk -F, '{print NF}' "$CSV")
if [[ "$cols" -ne 4 ]]; then
  echo "FAIL: expected 4 columns (hostname,ip,vcpu,ram), got $cols" >&2
  exit 1
fi
if [[ "$host" != "localhost" ]]; then
  echo "FAIL: expected hostname localhost, got '$host'" >&2
  exit 1
fi
if [[ ! "$ip" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "FAIL: second column doesn't look like an IPv4 address: '$ip'" >&2
  exit 1
fi
if [[ ! "$cpu" =~ ^[0-9]+$ ]]; then
  echo "FAIL: vcpu column is not a number: '$cpu'" >&2
  exit 1
fi
if [[ ! "$ram" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
  echo "FAIL: ram column is not a number: '$ram'" >&2
  exit 1
fi

echo "second run (values unchanged, so no new line expected)"
ansible-playbook -i localhost, -c local playbooks/vm_info_to_csv.yml >/dev/null
lines=$(wc -l <"$CSV")
if [[ "$lines" -ne 1 ]]; then
  echo "FAIL: second run changed the file to $lines lines" >&2
  exit 1
fi

echo "ok: 4 columns, no header, second run didn't add a duplicate"
