{ viddy }:

viddy.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [ ./fix-sgr-reset.patch ];
})
