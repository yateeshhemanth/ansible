# Ansible VM Inventory

An Ansible playbook that collects system information from Linux hosts and appends it to a CSV file.

## What it collects

[playbooks/vm_info_to_csv.yml](playbooks/vm_info_to_csv.yml) runs against all hosts in the inventory and gathers:

- Inventory hostname
- Default IPv4 address
- Number of CPUs, using `nproc`
- RAM in MB, using Ansible facts

It also runs `free -h`, but the value returned by that command is not written to the CSV.

## Run

Install Ansible on the control machine and provide an inventory of Linux hosts that Ansible can reach. For example, create `inventory.ini` with your own hosts:

```ini
[linux]
vm-01 ansible_host=<NODE_IP> ansible_user=<SSH_USER>
```

Then run:

```bash
ansible-playbook -i inventory.ini playbooks/vm_info_to_csv.yml
```

## Output

Each host gets its own record appended to `/tmp/vmpwc.csv` **on that host**. The playbook does not create a combined file on the control machine, and it does not write a CSV header.

The fields are written in this order:

```text
<inventory-hostname>,<ipv4-address>,<cpu-count>,<ram-mb>
```
