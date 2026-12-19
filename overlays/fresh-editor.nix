_final: prev: {
  fresh-editor = prev.fresh-editor.overrideAttrs (old: {
    patches =
      (old.patches or [ ])
      ++ prev.lib.optional (old.version == "0.5.11") ./fresh-editor/disk-pacing-test-mtime.patch;
  });
}
