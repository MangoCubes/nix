# Remove Miku :(
presentation=false

# Update unstable
update_unstable=false

# Update all
update_all=false

# Reboot after successful rebuild
reboot=false

# Install bootloader
# Without it, computer will not be able to boot into newer builds on reboot, and make it look like the computer is resetting every reboot
bootloader=false

# Boot mode
# Use boot instead of switch
boot_mode=false

flake="git+file://$HOME/Sync/NixConfig"

# echo "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPJ9m2s/tdx27U3vGRk6BH06qd0y47oqi2dCuozzGKug gitea@skew.ch" > /home/main/Temp/pub.key
# chmod 600 /home/main/Temp/pub.key
# export GIT_SSH_COMMAND="ssh -i /home/main/Temp/pub.key -o IdentitiesOnly=yes -p 2222 -l git"
# rebuild
export GIT_SSH_COMMAND="ssh -i @keyLocation@ -o IdentitiesOnly=yes -p 2222 -l git"

if [[ $1 == *"b"* ]]; then
    boot_mode=true
fi

if [[ $1 == *"p"* ]]; then
    presentation=true
fi

if [[ $1 == *"u"* ]]; then
    update_unstable=true
fi

if [[ $1 == *"a"* ]]; then
    update_all=true
fi

if [[ $1 == *"r"* ]]; then
	boot_mode=true
    reboot=true
fi

if [[ $1 == *"B"* ]]; then
    bootloader=true
fi

# Print the results
echo "Presentation mode: $presentation"
echo "Update unstable: $update_unstable"
echo "Update all: $update_all"
echo "Reboot after successful rebuild: $reboot"
echo "Install bootloader: $bootloader"
echo "Boot mode: $boot_mode"

device_name=$(hostname)
echo "Device: $device_name"

presentation_args=()
if [ "$presentation" = true ]; then
	presentation_args=(--override-input presentation "path:$HOME/Sync/NixConfig/desktop/inputs/presentation/true.nix")
fi

if [ "$update_unstable" = true ]; then
	nix flake update --flake "$flake" unstablePkg
fi

if [ "$update_all" = true ]; then
	nix flake update --flake "$flake"
fi

action="switch"
if [ "$boot_mode" = true ]; then
	action="boot"
fi

if [ "$bootloader" = true ]; then
	nixos-rebuild --flake "$flake#$device_name" "$action" "${presentation_args[@]}" --install-bootloader --no-reexec --sudo
else 
	nixos-rebuild --flake "$flake#$device_name" "$action" "${presentation_args[@]}" --no-reexec --sudo
fi

if [ $? -eq 0 ] && [ "$reboot" = true ]; then
    reboot
fi
