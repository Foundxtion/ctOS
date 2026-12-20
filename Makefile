NIXFMT_SHELL = nix-shell -p nixfmt \
	'python3.withPackages (ps: [ ps.tree-sitter ps.tree-sitter-grammars.tree-sitter-nix ])'

.PHONY: nixfmt nixfmt-check

nixfmt:
	$(NIXFMT_SHELL) --run 'python3 scripts/nixfmt.py'

nixfmt-check:
	$(NIXFMT_SHELL) --run 'python3 scripts/nixfmt.py --check'
