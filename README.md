# ansible

One playbook, `playbooks/vm_info_to_csv.yml`, that I wrote to pull basic specs off a bunch of Linux VMs without logging into each one. It records the hostname, IP, CPU count and RAM of every host in the inventory.

## Running it

There's no inventory in the repo, so make one:

```ini
# inventory.ini
[linux]
vm-01 ansible_host=<NODE_IP> ansible_user=<SSH_USER>
vm-02 ansible_host=<NODE_IP> ansible_user=<SSH_USER>
```

```bash
ansible-playbook -i inventory.ini playbooks/vm_info_to_csv.yml
```

## Where the output goes

Each host appends one line to `/tmp/vmpwc.csv` **on itself**, not on the machine you run Ansible from. There's no header row. A line looks like:

```text
vm-01,192.0.2.10,4,7.62
```

To get everything in one place I usually just collect the files afterwards:

```bash
ansible -i inventory.ini linux -m fetch -a "src=/tmp/vmpwc.csv dest=out/ flat=no"
```

## Tests

```bash
bash tests/check_csv_output.sh
```

This runs the playbook twice against localhost and checks that `/tmp/vmpwc.csv` has one line with four columns (hostname, IP, vCPU, RAM) and no header, and that the second run doesn't add a duplicate line. CI runs the same script.

## Notes

- The last column is RAM in **GB**, even though the fact it comes from is `ansible_memory_mb`. It gets divided by 1024.
- `free -h` runs but its output isn't used anywhere. The RAM value comes from Ansible facts.
- The file name says `vmpwc` but only hostname, IP, CPU and RAM are written.
- Running the playbook again appends another line per host, it doesn't replace the old one.
- `lineinfile` matches the whole line, so if a host's values haven't changed, a second run won't add a duplicate. If anything changed, you get a new line.

## TODO

- Write a single CSV on the control node with a header.
- Drop the unused `free -h` task.
