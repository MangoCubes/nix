set -euo pipefail;

url=https://cloud.skew.ch;
config=~/Sync/GeneralConfig/Nextcloud;
exclude=$config/sync-exclude.lst;
include=$config/dirs.lst;
root=~/Nextcloud;
user=$(secret-tool lookup Use Nextcloud_Username);
password=$(secret-tool lookup Use Nextcloud_Password);
obscured=$(rclone obscure - <<< "$password");

# s/^\s+//: Remove leading whitespaces
# s/\s+$//: Remove trailing whitespaces
# s/\/+$//: Remove trailing slashes
# /^(#|$)/d: Delete lines starting with #
entries() { sed -E 's/^\s+//; s/\s+$//; s/\/+$//; /^(#|$)/d' "$1"; };
[[ -r $include ]] || { echo "Cannot read included file list in $include"; exit 1; };
[[ -r $exclude ]] || { echo "Cannot read excluded file list in $exclude"; exit 1; };
mapfile -t names < <(entries "$include");
for name in "${names[@]}"; do
  [[ /$name/ != */../* ]] || { echo "Refusing to synchronise $name"; exit 1; };
done;
# Default excluded files
patterns=('.sync_*.db*');

mapfile -t excluded < <(entries "$exclude");

patterns+=("${excluded[@]#]}");

# Check if the provided path should be excluded or not
excluded() {
  local parts part pattern;
  IFS=/ read -ra parts <<< "$1";
  for part in "${parts[@]}" "$1"; do
    for pattern in "${patterns[@]}"; do
      if [[ $part == $pattern ]]; then return 0; fi;
    done;
  done;
  return 1;
};

sync_dir() {
  local d="$root/$1";
  mkdir -p "$d" || return 0;
  echo "Synchronising: $root/$1 with /$1";
  NC_USER=$user NC_PASSWORD=$password flock "$d" nextcloudcmd --non-interactive -h --exclude "$exclude" --path "/$1" "$d" "$url" || true;
};

watched=();
for name in "${names[@]}"; do
  if mkdir -p "$root/$name"; then watched+=("$root/$name"); fi;
  RCLONE_CONFIG=/dev/null RCLONE_WEBDAV_URL=$url/remote.php/webdav RCLONE_WEBDAV_USER=$user RCLONE_WEBDAV_PASS=$obscured rclone mkdir ":webdav:$name";
done;

(while true; do for name in "${names[@]}"; do sync_dir "$name"; done; sleep 300; done &);

while IFS= read -r path; do
  paths=("$path");
  while IFS= read -r -t 2 path; do paths+=("$path"); done;
  for name in "${names[@]}"; do
    for path in "${paths[@]}"; do
      if [[ $path == "$root/$name"/* ]] && ! excluded "${path#"$root/$name/"}"; then
        sync_dir "$name";
        break;
      fi;
    done;
  done;
done < <(inotifywait -m -r -e create,close_write,moved_to,moved_from,delete --format %w%f "${watched[@]}" || echo "inotifywait exited with code $?" >&2);
