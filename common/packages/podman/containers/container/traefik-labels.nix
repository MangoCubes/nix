{
  lib,
  name,
  domain,
}:
let
  flattenAttrs =
    prefix:
    lib.concatMapAttrs (
      key: value:
      if builtins.isAttrs value then
        flattenAttrs "${prefix}.${key}" value
      else
        { "${prefix}.${key}" = toString value; }
    );

  genRouters =
    index: entry:
    let
      routerName = "${name}-${toString index}";
      router = "traefik.http.routers.${routerName}";
      service = "traefik.http.services.s-${routerName}";
      certResolver =
        if entry.url == null then
          entry.certResolver
        else if lib.hasSuffix ".local" entry.url || lib.hasSuffix ".int" entry.url then
          "localca"
        else
          "letsencrypt";
    in
    {
      "${router}.rule" = if entry.url == null then entry.rule else "Host(`${entry.url}`)";
      # Ensure traffic can only enter via HTTPS
      "${router}.entrypoints" = "websecure";
      "${router}.service" = "s-${routerName}";
      "${router}.tls" = "true";
      "${router}.tls.certResolver" = certResolver;
      "${service}.loadbalancer.server.port" = toString entry.port;
    }
    // flattenAttrs router entry.extraRouterConfig
    // flattenAttrs service entry.extraServiceConfig;
in
lib.mkIf (domain != null) (
  { "traefik.enable" = "true"; } // lib.mergeAttrsList (lib.imap1 genRouters domain)
)
