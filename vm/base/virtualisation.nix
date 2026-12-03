{
  virtualisation = {
    graphics = false;
    writableStoreUseTmpfs = false;
    useNixStoreImage = true;
    writableStore = true;
    qemu.forceAccel = true;
  };
}
