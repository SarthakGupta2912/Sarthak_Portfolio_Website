import 'dart:js_interop';

@JS('document.hidden')
external bool get _documentHidden;

@JS('window.__sgEnterLite')
external void _enterLite(JSString? reason);

/// True while the tab is in the background. Frame rates collapse there, so the
/// performance guard must not mistake a hidden tab for a slow device.
bool pageIsHidden() => _documentHidden;

/// Reloads into the static edition defined in `web/index.html`. Used when the
/// WebGL scene cannot hold a usable frame rate even at the lowest tier.
void enterLiteMode(String reason) {
  try {
    _enterLite(reason.toJS);
  } catch (_) {
    // A stale shell without the handler is still better left alone than
    // crashing the frame loop.
  }
}
