{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    lanzaboote = {
      # pull upstream fix blocking evaluation
      url = "github:nix-community/lanzaboote/v1.2.0";
      # Optional but recommended to limit the size of your system closure
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    #Sienna builds stable
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.11";
    lanzaboote-stable = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      # Optional but recommended to limit the size of your system closure
      inputs = {
        nixpkgs.follows = "nixpkgs-stable";
      };
    };
  };
  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-stable,
      ...
    }@inputs:
    {

      # Hostnames
      nixosConfigurations = {

        Auburn = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [ ./Auburn ];
        };

        Selenium = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [ ./Selenium ];
        };

        Sienna = nixpkgs-stable.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [ ./Sienna ];
        };

        Amaranth = nixpkgs-stable.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [ ./Amaranth ];
        };


      };

      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;

    };
}
