# Redro OS website

The bilingual static project website lives in this directory.

## Enable GitHub Pages

1. Open the repository settings.
2. Open **Pages** under **Code and automation**.
3. Under **Build and deployment**, choose **Deploy from a branch**.
4. Select branch **main** and folder **/docs**, then save.

The expected project site URL is:

https://mhamedshasho.github.io/Redro-os-/

The repository currently reports GitHub Pages as disabled, so the site files are committed but the public website is not live until Pages is enabled.

## Content accuracy

The website describes the two documented editions:
- Redro OS Core — Fedora Linux with KDE Plasma.
- Redro OS Core Light — Debian GNU/Linux with XFCE.

The Fedora build entry point exists, but the Kickstart profile and verified ISO are not yet present. The Debian build workflow is not yet present in the repository. The site intentionally does not advertise downloads or claim release readiness.

The page uses the reviewed logo and wallpaper files from ../assets/images/.