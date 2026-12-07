{ lib
, rustPlatform
, fetchFromGitHub
, pkg-config
, gtk4
, glib
, wrapGAppsHook4
}:

# The standalone GTK4 sticky-notes app from johanan-23/gnome-sticky-notes.
# (The GNOME Shell extension in the same repo is pure JS and is not built here;
# this packages the Rust/GTK desktop app from src/.)
#
# Dynamic GTK build (not static like ast-grep) — GTK4 is not practical to
# statically link.
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sticky-notes";
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "johanan-23";
    repo = "gnome-sticky-notes";
    rev = "5e3b9b98e03955e4488b679ba39850a7538d49e4";
    hash = "sha256-z8iS1tDFKxYUeDKowd/Ulei0deKP4O8tx9Kdas88U8U=";
  };

  cargoHash = "sha256-mNwC9dFhNnEpuJ1SiBKPpnPB62uE6EvgDc9p3k5XBsg=";

  nativeBuildInputs = [ pkg-config wrapGAppsHook4 ];
  buildInputs = [ gtk4 glib ];

  # No tests in CI context.
  doCheck = false;

  meta = {
    description = "Sticky Notes GTK4 desktop app (johanan-23/gnome-sticky-notes)";
    homepage = "https://github.com/johanan-23/gnome-sticky-notes";
    license = lib.licenses.gpl2Plus;
    mainProgram = "sticky-notes";
    platforms = lib.platforms.linux;
  };
})
