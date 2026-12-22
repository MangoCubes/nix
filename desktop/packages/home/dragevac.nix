{ inputs, config, ... }:
let
  moveTo = name: bookmark: {
    title = "Move to ${name}";
    command = [
      "mv"
      "-t"
      bookmark.path
      "--"
      "%ITEMS"
    ];
    concat = " ";
    accept = [ "text/uri-list" ];
    block_self_drop = false;
  };
in
{
  imports = [ inputs.dragevac.homeManager.default ];
  programs.dragevac = {
    enable = true;
    settings = {
      keep_text = false;
      actions = [
        (moveTo "Quick Sync" config.custom.bookmarks.QuickSecure)
        (moveTo "Downloads" config.custom.bookmarks.Downloads)
      ];
    };
  };
}
