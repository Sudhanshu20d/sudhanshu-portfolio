import 'package:web/web.dart' as web;

String get currentSection {
  final hash = web.window.location.hash;
  return hash.length > 1 ? hash.substring(1) : 'hero';
}

Stream<String> get sectionChanges => web.EventStreamProviders.hashChangeEvent
    .forTarget(web.window)
    .map((_) => currentSection);

void pushSection(String section) {
  if (currentSection != section) {
    // The caller handles scrolling. Back/forward navigation fires hashchange.
    web.window.history.pushState(null, '', '#$section');
  }
}
