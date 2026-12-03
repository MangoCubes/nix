{
  virtualisation = {
    memorySize = 4096;
    diskSize = 65536;
    forwardPorts = [
      {
        host.address = "127.0.0.1";
        host.port = 2222;
        guest.port = 22;
      }
    ];
  };
}
