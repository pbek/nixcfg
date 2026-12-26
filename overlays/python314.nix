_final: prev: {
  python314 =
    if prev.python314.version == "3.14.11" then
      prev.python314.overrideAttrs (old: {
        passthru = old.passthru // {
          doc = old.passthru.doc.overrideAttrs (doc: {
            # Sphinx reads the scorer after leaving the configuration directory.
            postPatch = (doc.postPatch or "") + ''
              substituteInPlace Doc/conf.py \
                --replace-fail 'html_search_scorer = "tools/static/search_scorer.js"' \
                               'html_search_scorer = os.path.join(os.path.dirname(__file__), "tools/static/search_scorer.js")'
            '';
          });
        };
      })
    else
      prev.python314;
}
