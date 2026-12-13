import 'dev_log_strings.dart';

/// The English words of the log.
final class DevLogStringsEn implements DevLogStrings {
  const DevLogStringsEn();

  static String _n(int n, String one, String many) => n == 1 ? one : many;

  @override
  String get title => 'Developer log';
  @override
  String get back => 'Back';
  @override
  String get searchHint => 'Search the log';
  @override
  String get redactionNote =>
      'Only credentials are masked. Everything else is shown as it was.';

  @override
  String get filterAll => 'All';
  @override
  String get filterProblems => 'Problems';
  @override
  String get filterCalls => 'Calls';
  @override
  String get filterEvents => 'Events';
  @override
  String get filterBluetooth => 'Bluetooth';
  @override
  String get filterButton => 'Filter';
  @override
  String get filterSheetTitle => 'Show';
  @override
  String get filterReset => 'Reset';

  @override
  String entries(int n) => '$n ${_n(n, 'entry', 'entries')}';
  @override
  String count(int shown, int problems) =>
      '${entries(shown)} · '
      '$problems ${_n(problems, 'problem', 'problems')}';
  @override
  String dropped(int n) => '$n older ${_n(n, 'entry', 'entries')} dropped';
  @override
  String get emptyTitle => 'Nothing recorded yet';
  @override
  String get emptyBody =>
      'Calls, errors and events appear here as the app runs.';
  @override
  String get noMatchTitle => 'Nothing matches';
  @override
  String get noMatchBody =>
      'Change the filter or the search text. Type #12 to find entry 12.';

  @override
  String get clear => 'Clear';
  @override
  String get clearTitle => 'Clear the log?';
  @override
  String get clearBody =>
      'Every entry is deleted from this device. This cannot be undone.';
  @override
  String get clearConfirm => 'Clear';
  @override
  String get cancel => 'Cancel';
  @override
  String get copyAll => 'Copy all';
  @override
  String get copy => 'Copy';
  @override
  String get copied => 'Copied';
  @override
  String copiedAll(int n) => 'Copied $n ${_n(n, 'entry', 'entries')}';

  @override
  String get export => 'Export';
  @override
  String get exportTitle => 'Export as a text file';
  @override
  String get exportWhole => 'The whole log';
  @override
  String get exportFiltered => 'What the list shows now';
  @override
  String get exportSecretsNote =>
      'Credentials are in the file only if "Reveal secrets" is on.';
  @override
  String get exportFailed => 'The file could not be shared.';
  @override
  String exportDone(int n) => 'Shared $n ${_n(n, 'entry', 'entries')}';

  @override
  String get revealSecrets => 'Reveal secrets';
  @override
  String get revealNote =>
      'Shows tokens and passwords in full until the app closes.';

  @override
  String get stateCancelled => 'Cancelled';
  @override
  String get stateFailed => 'No response';
  @override
  String get stateWaiting => 'Waiting';

  @override
  String get today => 'Today';

  @override
  String get replay => 'replay';
  @override
  String retriedAs(String id) => 'retried as $id';

  @override
  String repeats(int n) => '×$n';

  @override
  String get eventNavigation => 'Screen';
  @override
  String get eventSession => 'Session';
  @override
  String get eventBluetooth => 'Bluetooth';
  @override
  String get eventInfo => 'Info';
  @override
  String get eventError => 'Error';
  @override
  String get eventFailure => 'Failure';

  @override
  String get tabRequest => 'Request';
  @override
  String get tabResponse => 'Response';
  @override
  String get copyCurl => 'Copy curl';
  @override
  String get copyDetails => 'Copy details';
  @override
  String get shareEntry => 'Share';
  @override
  String get shareFailed => 'Sharing is not available.';

  @override
  String get fieldEntry => 'Entry number';
  @override
  String get fieldStatus => 'Status';

  @override
  String get fieldOperation => 'Operation';
  @override
  String get fieldUrl => 'Full URL';
  @override
  String get fieldStarted => 'Start time';
  @override
  String get fieldDuration => 'Duration';
  @override
  String get fieldRequestId => 'Request id';
  @override
  String get fieldSize => 'Size';

  @override
  String get flagAborted => 'The app stopped reading the body before its end.';

  @override
  String get sectionError => 'Error';
  @override
  String get sectionDetail => 'Detail';

  @override
  String get truncated => 'Only the first part of this body is kept.';

  @override
  String get entryGoneTitle => 'This entry is gone';
  @override
  String get entryGoneBody =>
      'It was cleared, or the log was full and it was the oldest.';
  @override
  String get noResponseTitle => 'No response yet';

  @override
  String get bubbleOpen => 'Open the developer log';
  @override
  String unseenProblems(int n) => '$n unseen ${_n(n, 'problem', 'problems')}';

  @override
  String get callTitle => 'Request details';
  @override
  String get settingsTitle => 'Log settings';
  @override
  String get groupTop => 'Top of the page';
  @override
  String get topFacts => 'Facts at the top';
  @override
  String get groupOpening => 'When opening';
  @override
  String get opensOn => 'Opens on';
  @override
  String get headersAuto => 'Open Headers automatically';
  @override
  String get jsonDepth => 'JSON open depth';
  @override
  String get depthAll => 'All';
  @override
  String get groupText => 'Text';
  @override
  String get textSize => 'Text size';
  @override
  String get wrapLines => 'Wrap lines';
  @override
  String get groupSession => 'This session only';
  @override
  String get notSaved => 'Not saved. Hidden again when the app closes.';
  @override
  String get find => 'Search this page';
  @override
  String get findPrevious => 'Previous match';
  @override
  String get findNext => 'Next match';
  @override
  String get findClose => 'Close search';
  @override
  String get sectionBody => 'Body';
  @override
  String get noBody => 'No body';
  @override
  String ofTotal(int n, int total) => '$n of $total';
  @override
  String sectionHeaders(int n) => 'Headers $n';
  @override
  String get codeColours => 'Code colours';
  @override
  String get paletteLight => 'Light';
  @override
  String get paletteNavy => 'Navy';
  @override
  String get paletteBlack => 'Black';
}
