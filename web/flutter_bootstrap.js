{{flutter_js}}
{{flutter_build_config}}

// Boot the app without the legacy Flutter service worker. A service worker can
// keep serving an older build after a deploy (a common blank-page cause in
// Safari and Brave), and this site does not need offline app caching.
//
// Point CanvasKit at the copy that ships inside build/web instead of
// www.gstatic.com. The site then has no third-party runtime dependency, so it
// works behind strict privacy shields, content blockers and offline proxies.
_flutter.loader.load({
  config: {
    canvasKitBaseUrl: "canvaskit/",
  },
});
