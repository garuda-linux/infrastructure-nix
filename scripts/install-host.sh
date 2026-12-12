# shellcheck shell=bash
if [[ $# -lt 2 ]]; then
  echo "Usage: install-host <host> <ip> [nixos-anywhere args]"
  exit 1
fi
host=$1
ip=$2
shift 2

cd "$(git rev-parse --show-toplevel)" || exit

keys=$(mktemp -d)
trap 'rm -rf "$keys"' EXIT

ssh_dir="$keys$(dirname "$(nix eval --raw ".#nixosConfigurations.$host.config.garuda-lib.sshkeys.ed25519")")"
mkdir -p "$ssh_dir"

ssh-keygen -q -t ed25519 -N "" -C "root@$host" -f "$ssh_dir/ssh_host_ed25519_key"
ssh-keygen -q -t rsa -b 4096 -N "" -C "root@$host" -f "$ssh_dir/ssh_host_rsa_key"

echo "age key of $host: $(ssh-to-age <"$ssh_dir/ssh_host_ed25519_key.pub")"
echo "Add it to secrets/.sops.yaml, run 'sops updatekeys secrets/common.yaml' and create secrets/$host.yaml."
read -rp "Press Enter to install $host on $ip, this wipes its disks ..."

nixos-anywhere --flake ".#$host" --extra-files "$keys" --target-host "root@$ip" "$@"
