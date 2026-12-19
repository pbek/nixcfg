# Backport the project-name window title prefix.
# https://invent.kde.org/utilities/kate/-/merge_requests/2264
# Drop this once the feature ships in the Kate release used by nixpkgs.
_final: prev: {
  kdePackages = prev.kdePackages.overrideScope (
    _kfinal: kprev: {
      kate = kprev.kate.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          ./kde/kate-project-name-title-prefix.patch
        ];
      });
    }
  );
}
