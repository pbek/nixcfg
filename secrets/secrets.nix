# https://github.com/ryantm/agenix#tutorial

let
  pqRecipient = file: builtins.replaceStrings [ "\n" ] [ "" ] (builtins.readFile file);

  admin = pqRecipient ./recipients/admin.pub;
  mercury = pqRecipient ./recipients/mercury.pub;

  shared = {
    publicKeys = [
      admin
      (pqRecipient ./recipients/astra.pub)
      (pqRecipient ./recipients/caliban.pub)
      (pqRecipient ./recipients/gaia.pub)
      (pqRecipient ./recipients/hyperion.pub)
      (pqRecipient ./recipients/jupiter.pub)
      mercury
      (pqRecipient ./recipients/pluto.pub)
      (pqRecipient ./recipients/rhea.pub)
      (pqRecipient ./recipients/sinope.pub)
      (pqRecipient ./recipients/venus.pub)
    ];
  };
in
{
  "atuin.age" = shared;
  "github-token.age" = shared;
  "id_ecdsa_sk.age" = shared;
  "neosay.age" = shared;
  "nixpkgs-review.age" = shared;
  "pia-pass.age" = shared;
  "pia-user.age" = shared;
  "qc-config.age" = shared;

  "openchamber-ui-password.age".publicKeys = [
    admin
    mercury
  ];
}
