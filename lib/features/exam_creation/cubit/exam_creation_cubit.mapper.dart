// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'exam_creation_cubit.dart';

class ExamCreationStateMapper extends ClassMapperBase<ExamCreationState> {
  ExamCreationStateMapper._();

  static ExamCreationStateMapper? _instance;
  static ExamCreationStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ExamCreationStateMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'ExamCreationState';

  static String _$id(ExamCreationState v) => v.id;
  static const Field<ExamCreationState, String> _f$id = Field('id', _$id);
  static DateTime _$opensAt(ExamCreationState v) => v.opensAt;
  static const Field<ExamCreationState, DateTime> _f$opensAt = Field(
    'opensAt',
    _$opensAt,
  );
  static DateTime _$closesAt(ExamCreationState v) => v.closesAt;
  static const Field<ExamCreationState, DateTime> _f$closesAt = Field(
    'closesAt',
    _$closesAt,
  );
  static bool _$saving(ExamCreationState v) => v.saving;
  static const Field<ExamCreationState, bool> _f$saving = Field(
    'saving',
    _$saving,
    opt: true,
    def: false,
  );
  static bool _$publishing(ExamCreationState v) => v.publishing;
  static const Field<ExamCreationState, bool> _f$publishing = Field(
    'publishing',
    _$publishing,
    opt: true,
    def: false,
  );
  static bool _$loadingContent(ExamCreationState v) => v.loadingContent;
  static const Field<ExamCreationState, bool> _f$loadingContent = Field(
    'loadingContent',
    _$loadingContent,
    opt: true,
    def: false,
  );
  static bool _$uploading(ExamCreationState v) => v.uploading;
  static const Field<ExamCreationState, bool> _f$uploading = Field(
    'uploading',
    _$uploading,
    opt: true,
    def: false,
  );
  static bool _$keyChanged(ExamCreationState v) => v.keyChanged;
  static const Field<ExamCreationState, bool> _f$keyChanged = Field(
    'keyChanged',
    _$keyChanged,
    opt: true,
    def: false,
  );
  static bool _$showErrors(ExamCreationState v) => v.showErrors;
  static const Field<ExamCreationState, bool> _f$showErrors = Field(
    'showErrors',
    _$showErrors,
    opt: true,
    def: false,
  );
  static String? _$bookletName(ExamCreationState v) => v.bookletName;
  static const Field<ExamCreationState, String> _f$bookletName = Field(
    'bookletName',
    _$bookletName,
    opt: true,
  );
  static String? _$uploadError(ExamCreationState v) => v.uploadError;
  static const Field<ExamCreationState, String> _f$uploadError = Field(
    'uploadError',
    _$uploadError,
    opt: true,
  );
  static String? _$saveError(ExamCreationState v) => v.saveError;
  static const Field<ExamCreationState, String> _f$saveError = Field(
    'saveError',
    _$saveError,
    opt: true,
  );
  static String? _$keyError(ExamCreationState v) => v.keyError;
  static const Field<ExamCreationState, String> _f$keyError = Field(
    'keyError',
    _$keyError,
    opt: true,
  );
  static Map<int, int>? _$answers(ExamCreationState v) => v.answers;
  static const Field<ExamCreationState, Map<int, int>> _f$answers = Field(
    'answers',
    _$answers,
    opt: true,
  );
  static String _$title(ExamCreationState v) => v.title;
  static const Field<ExamCreationState, String> _f$title = Field(
    'title',
    _$title,
    opt: true,
    def: '',
  );
  static ExamCreationType _$type(ExamCreationState v) => v.type;
  static const Field<ExamCreationState, ExamCreationType> _f$type = Field(
    'type',
    _$type,
    opt: true,
    def: ExamCreationType.multipleChoice,
  );
  static int _$questionCount(ExamCreationState v) => v.questionCount;
  static const Field<ExamCreationState, int> _f$questionCount = Field(
    'questionCount',
    _$questionCount,
    opt: true,
    def: 20,
  );
  static int _$durationMinutes(ExamCreationState v) => v.durationMinutes;
  static const Field<ExamCreationState, int> _f$durationMinutes = Field(
    'durationMinutes',
    _$durationMinutes,
    opt: true,
    def: 60,
  );
  static bool _$isPersisted(ExamCreationState v) => v.isPersisted;
  static const Field<ExamCreationState, bool> _f$isPersisted = Field(
    'isPersisted',
    _$isPersisted,
    opt: true,
    def: false,
  );
  static String? _$bookletFileId(ExamCreationState v) => v.bookletFileId;
  static const Field<ExamCreationState, String> _f$bookletFileId = Field(
    'bookletFileId',
    _$bookletFileId,
    opt: true,
  );
  static int _$negativeMarkNumerator(ExamCreationState v) =>
      v.negativeMarkNumerator;
  static const Field<ExamCreationState, int> _f$negativeMarkNumerator = Field(
    'negativeMarkNumerator',
    _$negativeMarkNumerator,
    opt: true,
    def: 0,
  );
  static int _$negativeMarkDenominator(ExamCreationState v) =>
      v.negativeMarkDenominator;
  static const Field<ExamCreationState, int> _f$negativeMarkDenominator = Field(
    'negativeMarkDenominator',
    _$negativeMarkDenominator,
    opt: true,
    def: 1,
  );
  static bool _$practiceEnabled(ExamCreationState v) => v.practiceEnabled;
  static const Field<ExamCreationState, bool> _f$practiceEnabled = Field(
    'practiceEnabled',
    _$practiceEnabled,
    opt: true,
    def: false,
  );
  static int _$practiceAttemptLimit(ExamCreationState v) =>
      v.practiceAttemptLimit;
  static const Field<ExamCreationState, int> _f$practiceAttemptLimit = Field(
    'practiceAttemptLimit',
    _$practiceAttemptLimit,
    opt: true,
    def: 0,
  );
  static bool _$busy(ExamCreationState v) => v.busy;
  static const Field<ExamCreationState, bool> _f$busy = Field(
    'busy',
    _$busy,
    mode: FieldMode.member,
  );

  @override
  final MappableFields<ExamCreationState> fields = const {
    #id: _f$id,
    #opensAt: _f$opensAt,
    #closesAt: _f$closesAt,
    #saving: _f$saving,
    #publishing: _f$publishing,
    #loadingContent: _f$loadingContent,
    #uploading: _f$uploading,
    #keyChanged: _f$keyChanged,
    #showErrors: _f$showErrors,
    #bookletName: _f$bookletName,
    #uploadError: _f$uploadError,
    #saveError: _f$saveError,
    #keyError: _f$keyError,
    #answers: _f$answers,
    #title: _f$title,
    #type: _f$type,
    #questionCount: _f$questionCount,
    #durationMinutes: _f$durationMinutes,
    #isPersisted: _f$isPersisted,
    #bookletFileId: _f$bookletFileId,
    #negativeMarkNumerator: _f$negativeMarkNumerator,
    #negativeMarkDenominator: _f$negativeMarkDenominator,
    #practiceEnabled: _f$practiceEnabled,
    #practiceAttemptLimit: _f$practiceAttemptLimit,
    #busy: _f$busy,
  };

  static ExamCreationState _instantiate(DecodingData data) {
    return ExamCreationState(
      id: data.dec(_f$id),
      opensAt: data.dec(_f$opensAt),
      closesAt: data.dec(_f$closesAt),
      saving: data.dec(_f$saving),
      publishing: data.dec(_f$publishing),
      loadingContent: data.dec(_f$loadingContent),
      uploading: data.dec(_f$uploading),
      keyChanged: data.dec(_f$keyChanged),
      showErrors: data.dec(_f$showErrors),
      bookletName: data.dec(_f$bookletName),
      uploadError: data.dec(_f$uploadError),
      saveError: data.dec(_f$saveError),
      keyError: data.dec(_f$keyError),
      answers: data.dec(_f$answers),
      title: data.dec(_f$title),
      type: data.dec(_f$type),
      questionCount: data.dec(_f$questionCount),
      durationMinutes: data.dec(_f$durationMinutes),
      isPersisted: data.dec(_f$isPersisted),
      bookletFileId: data.dec(_f$bookletFileId),
      negativeMarkNumerator: data.dec(_f$negativeMarkNumerator),
      negativeMarkDenominator: data.dec(_f$negativeMarkDenominator),
      practiceEnabled: data.dec(_f$practiceEnabled),
      practiceAttemptLimit: data.dec(_f$practiceAttemptLimit),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ExamCreationState fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ExamCreationState>(map);
  }

  static ExamCreationState fromJson(String json) {
    return ensureInitialized().decodeJson<ExamCreationState>(json);
  }
}

mixin ExamCreationStateMappable {
  String toJson() {
    return ExamCreationStateMapper.ensureInitialized()
        .encodeJson<ExamCreationState>(this as ExamCreationState);
  }

  Map<String, dynamic> toMap() {
    return ExamCreationStateMapper.ensureInitialized()
        .encodeMap<ExamCreationState>(this as ExamCreationState);
  }

  ExamCreationStateCopyWith<
    ExamCreationState,
    ExamCreationState,
    ExamCreationState
  >
  get copyWith =>
      _ExamCreationStateCopyWithImpl<ExamCreationState, ExamCreationState>(
        this as ExamCreationState,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ExamCreationStateMapper.ensureInitialized().stringifyValue(
      this as ExamCreationState,
    );
  }

  @override
  bool operator ==(Object other) {
    return ExamCreationStateMapper.ensureInitialized().equalsValue(
      this as ExamCreationState,
      other,
    );
  }

  @override
  int get hashCode {
    return ExamCreationStateMapper.ensureInitialized().hashValue(
      this as ExamCreationState,
    );
  }
}

extension ExamCreationStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ExamCreationState, $Out> {
  ExamCreationStateCopyWith<$R, ExamCreationState, $Out>
  get $asExamCreationState => $base.as(
    (v, t, t2) => _ExamCreationStateCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class ExamCreationStateCopyWith<
  $R,
  $In extends ExamCreationState,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  MapCopyWith<$R, int, int, ObjectCopyWith<$R, int, int>>? get answers;
  $R call({
    String? id,
    DateTime? opensAt,
    DateTime? closesAt,
    bool? saving,
    bool? publishing,
    bool? loadingContent,
    bool? uploading,
    bool? keyChanged,
    bool? showErrors,
    String? bookletName,
    String? uploadError,
    String? saveError,
    String? keyError,
    Map<int, int>? answers,
    String? title,
    ExamCreationType? type,
    int? questionCount,
    int? durationMinutes,
    bool? isPersisted,
    String? bookletFileId,
    int? negativeMarkNumerator,
    int? negativeMarkDenominator,
    bool? practiceEnabled,
    int? practiceAttemptLimit,
  });
  ExamCreationStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ExamCreationStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ExamCreationState, $Out>
    implements ExamCreationStateCopyWith<$R, ExamCreationState, $Out> {
  _ExamCreationStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ExamCreationState> $mapper =
      ExamCreationStateMapper.ensureInitialized();
  @override
  MapCopyWith<$R, int, int, ObjectCopyWith<$R, int, int>>? get answers =>
      $value.answers != null
      ? MapCopyWith(
          $value.answers!,
          (v, t) => ObjectCopyWith(v, $identity, t),
          (v) => call(answers: v),
        )
      : null;
  @override
  $R call({
    String? id,
    DateTime? opensAt,
    DateTime? closesAt,
    bool? saving,
    bool? publishing,
    bool? loadingContent,
    bool? uploading,
    bool? keyChanged,
    bool? showErrors,
    Object? bookletName = $none,
    Object? uploadError = $none,
    Object? saveError = $none,
    Object? keyError = $none,
    Object? answers = $none,
    String? title,
    ExamCreationType? type,
    int? questionCount,
    int? durationMinutes,
    bool? isPersisted,
    Object? bookletFileId = $none,
    int? negativeMarkNumerator,
    int? negativeMarkDenominator,
    bool? practiceEnabled,
    int? practiceAttemptLimit,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (opensAt != null) #opensAt: opensAt,
      if (closesAt != null) #closesAt: closesAt,
      if (saving != null) #saving: saving,
      if (publishing != null) #publishing: publishing,
      if (loadingContent != null) #loadingContent: loadingContent,
      if (uploading != null) #uploading: uploading,
      if (keyChanged != null) #keyChanged: keyChanged,
      if (showErrors != null) #showErrors: showErrors,
      if (bookletName != $none) #bookletName: bookletName,
      if (uploadError != $none) #uploadError: uploadError,
      if (saveError != $none) #saveError: saveError,
      if (keyError != $none) #keyError: keyError,
      if (answers != $none) #answers: answers,
      if (title != null) #title: title,
      if (type != null) #type: type,
      if (questionCount != null) #questionCount: questionCount,
      if (durationMinutes != null) #durationMinutes: durationMinutes,
      if (isPersisted != null) #isPersisted: isPersisted,
      if (bookletFileId != $none) #bookletFileId: bookletFileId,
      if (negativeMarkNumerator != null)
        #negativeMarkNumerator: negativeMarkNumerator,
      if (negativeMarkDenominator != null)
        #negativeMarkDenominator: negativeMarkDenominator,
      if (practiceEnabled != null) #practiceEnabled: practiceEnabled,
      if (practiceAttemptLimit != null)
        #practiceAttemptLimit: practiceAttemptLimit,
    }),
  );
  @override
  ExamCreationState $make(CopyWithData data) => ExamCreationState(
    id: data.get(#id, or: $value.id),
    opensAt: data.get(#opensAt, or: $value.opensAt),
    closesAt: data.get(#closesAt, or: $value.closesAt),
    saving: data.get(#saving, or: $value.saving),
    publishing: data.get(#publishing, or: $value.publishing),
    loadingContent: data.get(#loadingContent, or: $value.loadingContent),
    uploading: data.get(#uploading, or: $value.uploading),
    keyChanged: data.get(#keyChanged, or: $value.keyChanged),
    showErrors: data.get(#showErrors, or: $value.showErrors),
    bookletName: data.get(#bookletName, or: $value.bookletName),
    uploadError: data.get(#uploadError, or: $value.uploadError),
    saveError: data.get(#saveError, or: $value.saveError),
    keyError: data.get(#keyError, or: $value.keyError),
    answers: data.get(#answers, or: $value.answers),
    title: data.get(#title, or: $value.title),
    type: data.get(#type, or: $value.type),
    questionCount: data.get(#questionCount, or: $value.questionCount),
    durationMinutes: data.get(#durationMinutes, or: $value.durationMinutes),
    isPersisted: data.get(#isPersisted, or: $value.isPersisted),
    bookletFileId: data.get(#bookletFileId, or: $value.bookletFileId),
    negativeMarkNumerator: data.get(
      #negativeMarkNumerator,
      or: $value.negativeMarkNumerator,
    ),
    negativeMarkDenominator: data.get(
      #negativeMarkDenominator,
      or: $value.negativeMarkDenominator,
    ),
    practiceEnabled: data.get(#practiceEnabled, or: $value.practiceEnabled),
    practiceAttemptLimit: data.get(
      #practiceAttemptLimit,
      or: $value.practiceAttemptLimit,
    ),
  );

  @override
  ExamCreationStateCopyWith<$R2, ExamCreationState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ExamCreationStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

