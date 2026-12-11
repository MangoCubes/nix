{ secrets, ... }:
{
  security.pki = {
    # My root certificate is trusted by default
    certificateFiles = [ "${secrets.res}/keys/root.crt" ];
    caCertificateBlacklist = [
      "Comodo AAA Services root"
    ];
  };
}
