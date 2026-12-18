{
  nixos.hokage.features.programs."opencode.nix" =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config) hokage;
      cfg = hokage.programs.opencode;
      inherit (lib)
        mkEnableOption
        ;
    in
    {
      options.hokage.programs.opencode = {
        enable = mkEnableOption "AI coding agent built for the terminal" // {
          default = hokage.role == "desktop";
        };
      };

      config = lib.mkIf cfg.enable {
        # Set Azure resource name for applications that need it, e.g., opencode
        environment.sessionVariables = {
          AZURE_RESOURCE_NAME = "zid-digitalisation-coding";
        };

        programs.fish.shellAliases = {
          oc = "opencode";
          occ = "opencode -c";
        };

        home-manager.users = lib.genAttrs hokage.users (_userName: {
          programs = {
            # https://github.com/anomalyco/opencode
            # Use "/connect" to connect to GitHub Copilot, Azure OpenAI, or LiteLLM
            opencode = {
              enable = true;
              package = pkgs.opencode;
              enableMcpIntegration = true;
              skills.markdown = ../../hokage/skills/markdown/SKILL.md;
              settings = {
                providers = {
                  litellm = {
                    name = "LiteLLM TU Graz (Dev)";
                    settings.baseURL = "http://localhost:4000";
                  };

                  # OpenCode 2 auto-discovers vLLM by polling http://127.0.0.1:8000/health every 30 seconds,
                  # which collides with local dev servers on port 8000; point it at an unused port instead
                  vllm = {
                    settings = {
                      baseURL = "http://127.0.0.1:1/v1";
                    };
                  };
                };
              };
            };
          };
          # Only add the openchamber package on hosts that explicitly enable the
          # openchamber module (currently mercury), instead of all desktops.
          home.packages = lib.optional config.hokage.programs.openchamber.enable pkgs.openchamber;
        });
      };
    };
}
