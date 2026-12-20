# Declarative application configurations and managed policies.
{ ... }:

let
  # Chrome Web Store extension IDs to force-install in Brave.
  # Add new IDs here to install additional extensions declaratively.
  braveExtensions = [
    "nngceckbapebfimnlniiiahkandclblb" # Bitwarden Password Manager
    "mnjggcdmjocbbbhaepdhchncahnbgone" # SponsorBlock for YouTube
  ];
in
{
  # Brave managed policy (ExtensionInstallForcelist)
  environment.etc."brave/policies/managed/extensions.json".text = builtins.toJSON {
    ExtensionInstallForcelist = map
      (id: "${id};https://clients2.google.com/service/update2/crx")
      braveExtensions;
  };
}
