{ pkgsStatic }:

pkgsStatic.viddy.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [ ./fix-sgr-reset.patch ];
  passthru = (old.passthru or { }) // { binaryRelease = "-static"; };
})
