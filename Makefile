PKG := kernel-and-init

run:
	nix run .#qemu


.PHONY: db
db: ; @cat -- EDITING.md
