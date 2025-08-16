{

  description = "A small bootable OS with just a kernel and init"

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:

  let

    system = "x86_64-linux";

    pkgs = import nixpkgs { inherit system; };

    cc = "${pkgs.pkgsStatic.stdenv.cc}";
    CC = "${cc}/bin/x86_64-unknown-linux-musl-cc";

    kernel = pkgs.linuxPackages_latest.kernel;

    init = pkgs.stdenv.mkDerivation {
      pname = "init";
      version = "1.0";
      src = ./init.c;
      dontUnpack = true;
      nativeBuildInputs = [ cc ];
      buildPhase = ''
        ${CC} -static -o init "$src"
      '';
      installPhase = ''
        mkdir -p $out
        cp init $out/init
      '';
    };

    initramfs = pkgs.runCommand "initramfs.cpio.gz"
      { nativeBuildInputs = with pkgs; [ coreutils findutils cpio gzip ]; }
      ''
      mkdir -p root
      cp ${init}/init root/init
      (cd root; find . -print0 | cpio --null -o -H newc) | gzip -9 > $out
      '';
  in

  with pkgs;

  {

    packages.${system} = {

      inherit kernel init initramfs;

    };

    apps.${system} = {
      qemu = {
        type = "app";
        program = toString (pkgs.writeShellScript "run-qemu" ''
          exec ${qemu_kvm}/bin/qemu-system-x86_64 \
            -nographic -m 256 \
            -kernel ${kernel}/bzImage \
            -initrd ${initramfs} \
            -append "console=ttyS0 init=/init" \
            -no-reboot
        '');
      };
    };
  };
}

