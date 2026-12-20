{
	config,
	lib,
	pkgs,
	...
}:
let
	cfg = config.fndx.packages.csharpkit;
	riderBlocked = pkgs.rider.meta.insecure && !pkgs.rider.meta.available;
	dotnet-sdk = (
		with pkgs.dotnetCorePackages;
		combinePackages [
			sdk_10_0
			sdk_9_0
			sdk_8_0
		]
	);
in
with lib;
{
	options = {
		fndx.packages.csharpkit.enable = mkEnableOption "C# development kit for ctOS";
		fndx.packages.csharpkit.dotnetPackage = mkOption {
			type = lib.types.package;
			default = dotnet-sdk;
			description = "The dotnet package version to use";
		};
	};

	config = mkIf cfg.enable {
		environment.systemPackages = [ cfg.dotnetPackage ] ++ optional (!riderBlocked) pkgs.rider;
		warnings = optional riderBlocked "Nixpkgs marks Rider as insecure. The C# kit is installing the .NET SDK without Rider.";

		environment.variables = {
			DOTNET_ROOT = "${cfg.dotnetPackage}/share/dotnet";
		};
	};
}
