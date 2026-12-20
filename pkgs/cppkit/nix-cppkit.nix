{
	config,
	lib,
	pkgs,
	...
}:
let
	cfg = config.fndx.packages.cppkit;
	clionBlocked = pkgs.clion.meta.insecure && !pkgs.clion.meta.available;
in
with lib;
{
	options = {
		fndx.packages.cppkit.enable = mkEnableOption "Cpp development kit for ctOS";
	};

	config = mkIf cfg.enable {
		environment.systemPackages =
			(with pkgs; [
				clang
				clang-tools
				gcc
				gnumake
				cmake
			])
			++ optional (!clionBlocked) pkgs.clion;
		warnings = optional clionBlocked "Nixpkgs marks CLion as insecure. The C++ kit is installing the toolchain without CLion.";
	};
}
