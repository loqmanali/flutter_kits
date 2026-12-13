import 'dev_log_strings_ar.dart';
import 'dev_log_strings_en.dart';

/// Every word the log's screens print. The exported file is not here: it is
/// English whatever the app's language (see `LogText`).
///
/// A host passes its own implementation to `DevLogHost(strings:)`, or leaves
/// it out and gets [en] or [ar] by the ambient locale. Numbers are passed in
/// as plain integers; plurals are the implementation's business.
abstract interface class DevLogStrings {
  /// English.
  static const DevLogStrings en = DevLogStringsEn();

  /// Simple Modern Standard Arabic.
  static const DevLogStrings ar = DevLogStringsAr();

  String get title;
  String get back;
  String get searchHint;
  String get redactionNote;

  String get filterAll;
  String get filterProblems;
  String get filterCalls;
  String get filterEvents;
  String get filterBluetooth;
  String get filterButton;
  String get filterSheetTitle;
  String get filterReset;

  String entries(int n);
  String count(int shown, int problems);
  String dropped(int n);
  String get emptyTitle;
  String get emptyBody;
  String get noMatchTitle;
  String get noMatchBody;

  String get clear;
  String get clearTitle;
  String get clearBody;
  String get clearConfirm;
  String get cancel;
  String get copyAll;
  String get copy;
  String get copied;
  String copiedAll(int n);

  String get export;
  String get exportTitle;
  String get exportWhole;
  String get exportFiltered;
  String get exportSecretsNote;
  String get exportFailed;
  String exportDone(int n);

  String get revealSecrets;
  String get revealNote;

  String get stateCancelled;
  String get stateFailed;
  String get stateWaiting;
  String get today;

  String get replay;
  String retriedAs(String id);
  String repeats(int n);

  String get eventNavigation;
  String get eventSession;
  String get eventBluetooth;
  String get eventInfo;
  String get eventError;
  String get eventFailure;

  /// What stands for a long opaque value inside a preview.

  /// Explains [longCode] under the preview, where the mark itself cannot
  /// carry words (right-to-left words inside left-to-right code).

  String get tabRequest;
  String get tabResponse;
  String get copyCurl;
  String get copyDetails;
  String get shareEntry;
  String get shareFailed;

  String get fieldEntry;
  String get fieldStatus;
  String get fieldOperation;
  String get fieldUrl;
  String get fieldStarted;
  String get fieldDuration;
  String get fieldRequestId;
  String get fieldSize;

  String get flagAborted;

  String get sectionError;
  String get sectionDetail;
  String get truncated;

  String get entryGoneTitle;
  String get entryGoneBody;
  String get noResponseTitle;

  String get bubbleOpen;
  String unseenProblems(int n);

  String get callTitle;
  String get settingsTitle;
  String get groupTop;
  String get topFacts;
  String get groupOpening;
  String get opensOn;
  String get headersAuto;
  String get jsonDepth;
  String get depthAll;
  String get groupText;
  String get textSize;
  String get wrapLines;
  String get groupSession;
  String get notSaved;
  String get find;
  String get findPrevious;
  String get findNext;
  String get findClose;
  String get sectionBody;
  String get noBody;
  String ofTotal(int n, int total);
  String sectionHeaders(int n);
  String get codeColours;
  String get paletteLight;
  String get paletteNavy;
  String get paletteBlack;
}
