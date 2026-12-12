umask 077

volume=$(podman volume inspect "$ssl_volume" --format '{{.Mountpoint}}')
storage="$volume/$storage"

echo "Stopping Traefik..."
systemctl --user stop podman-traefik
echo "Removing .local and .int certificates..."
jq '.localca.Certificates |= map(select([.domain.main] + (.domain.sans // []) | any(test("\\.(local|int)\\.?$"; "i")) | not))' "$storage" > "$storage.tmp" \
    && mv "$storage.tmp" "$storage" \
    || echo "Could not update $storage, keeping the old certificates"
echo "Starting Traefik..."
systemctl --user start podman-traefik
echo "Done!"
