{ config, ... }:
[
  {
    key = "k";
    desc = "Keys";
    cmd = "dragevac dir ${config.custom.bookmarks.Secrets.path}";
  }
  {
    key = "t";
    desc = "Temp";
    cmd = "dragevac dir ${config.custom.bookmarks.Temp.path}";
  }
]
