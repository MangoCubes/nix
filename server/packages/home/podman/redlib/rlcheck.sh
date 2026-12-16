status=$(
    podman exec gluetun-redlib wget -qO- -T 5 -t 2 "http://127.0.0.1:8080/healthz/reddit.json" |
        jq -er ".message"
)
echo "Status: $status"
if [[ $status == "blocked" ]]; then
    systemctl --user restart podman-redlib
fi
