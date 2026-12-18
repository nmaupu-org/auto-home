{
  description = "Home NixOS configurations";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    sops-nix = {
      url = "github:mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, sops-nix, nixos-hardware }:
  let
    constants = {
      network = {
        lan        = "192.168.12.0/24";
        k3sPodCidr = "10.42.0.0/16";
      };
      hosts = {
        nasIp     = "192.168.12.8";
        iotIp     = "192.168.12.40";
        worker1Ip = "192.168.12.41";
        # worker2: DHCP-assigned for now; will take over iotIp once iot is decommissioned
      };
    };
  in {
    nixosConfigurations.nas = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit constants; };
      modules = [
        sops-nix.nixosModules.sops
        ./hosts/nas/configuration.nix
      ];
    };

    nixosConfigurations.iot = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit constants; };
      modules = [
        sops-nix.nixosModules.sops
        ./hosts/iot/configuration.nix
      ];
    };

    nixosConfigurations.worker1 = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit constants; };
      modules = [
        sops-nix.nixosModules.sops
        ./hosts/worker1/configuration.nix
      ];
    };

    nixosConfigurations.worker2 = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit constants; };
      modules = [
        sops-nix.nixosModules.sops
        ./hosts/worker2/configuration.nix
      ];
    };

    nixosConfigurations.bastion = nixpkgs.lib.nixosSystem {
      system = "aarch64-linux";
      specialArgs = { inherit constants; };
      modules = [
        sops-nix.nixosModules.sops
        nixos-hardware.nixosModules.raspberry-pi-4
        ./hosts/bastion/configuration.nix
      ];
    };
  };
}
