PKG := kernel-and-init

run:
	nix run .#qemu
