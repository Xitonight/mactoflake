{
  self,
  inputs,
  ...
}:

{
  flake.nixosModules.core = {
    imports = [
      self.nixosModules.base

      self.nixosModules.audio
      self.nixosModules.bitwarden
      self.nixosModules.bluetooth
      self.nixosModules.containers
      self.nixosModules.fonts
      self.nixosModules.gpu-screen-recorder
      self.nixosModules.greetd
      self.nixosModules.hyprland
      self.nixosModules.kanata
      self.nixosModules.mtp
      self.nixosModules.onepassword
      self.nixosModules.openvpn
      self.nixosModules.packages
      self.nixosModules.polkit
      self.nixosModules.power
      # Disabled: rquickshare 0.11.5 fails to compile bluer 0.17.3 under nixpkgs 27.05 Rust.
      # self.nixosModules.quickshare
      self.nixosModules.steam
      self.nixosModules.udev
      self.nixosModules.virtualization
    ];
  };
}
