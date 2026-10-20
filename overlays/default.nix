{inputs, ...}: {
  additions = final: _prev: import ../packages {pkgs = final;};

  modifications = final: prev: {
    nib = inputs.nib.packages.${final.stdenv.hostPlatform.system}.default;
  };
}
