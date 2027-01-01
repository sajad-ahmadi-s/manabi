// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'participation_cubit.dart';

class ParticipationStateMapper extends ClassMapperBase<ParticipationState> {
  ParticipationStateMapper._();

  static ParticipationStateMapper? _instance;
  static ParticipationStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ParticipationStateMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'ParticipationState';

  static ParticipationStatus _$status(ParticipationState v) => v.status;
  static const Field<ParticipationState, ParticipationStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: ParticipationStatus.initial,
  );
  static AttemptRecord? _$record(ParticipationState v) => v.record;
  static const Field<ParticipationState, AttemptRecord> _f$record = Field(
    'record',
    _$record,
    opt: true,
  );
  static int _$question(ParticipationState v) => v.question;
  static const Field<ParticipationState, int> _f$question = Field(
    'question',
    _$question,
    opt: true,
    def: 1,
  );
  static Map<int, int> _$answers(ParticipationState v) => v.answers;
  static const Field<ParticipationState, Map<int, int>> _f$answers = Field(
    'answers',
    _$answers,
    opt: true,
    def: const {},
  );
  static DateTime? _$localDeadline(ParticipationState v) => v.localDeadline;
  static const Field<ParticipationState, DateTime> _f$localDeadline = Field(
    'localDeadline',
    _$localDeadline,
    opt: true,
  );
  static Duration _$remaining(ParticipationState v) => v.remaining;
  static const Field<ParticipationState, Duration> _f$remaining = Field(
    'remaining',
    _$remaining,
    opt: true,
    def: Duration.zero,
  );
  static int? _$pendingQuestion(ParticipationState v) => v.pendingQuestion;
  static const Field<ParticipationState, int> _f$pendingQuestion = Field(
    'pendingQuestion',
    _$pendingQuestion,
    opt: true,
  );
  static int? _$pendingOption(ParticipationState v) => v.pendingOption;
  static const Field<ParticipationState, int> _f$pendingOption = Field(
    'pendingOption',
    _$pendingOption,
    opt: true,
  );
  static bool _$saving(ParticipationState v) => v.saving;
  static const Field<ParticipationState, bool> _f$saving = Field(
    'saving',
    _$saving,
    opt: true,
    def: false,
  );
  static bool _$submitting(ParticipationState v) => v.submitting;
  static const Field<ParticipationState, bool> _f$submitting = Field(
    'submitting',
    _$submitting,
    opt: true,
    def: false,
  );
  static bool _$refreshPending(ParticipationState v) => v.refreshPending;
  static const Field<ParticipationState, bool> _f$refreshPending = Field(
    'refreshPending',
    _$refreshPending,
    opt: true,
    def: false,
  );
  static AttemptIssue? _$issue(ParticipationState v) => v.issue;
  static const Field<ParticipationState, AttemptIssue> _f$issue = Field(
    'issue',
    _$issue,
    opt: true,
  );
  static ParticipationEvent? _$event(ParticipationState v) => v.event;
  static const Field<ParticipationState, ParticipationEvent> _f$event = Field(
    'event',
    _$event,
    opt: true,
  );
  static Uint8List? _$booklet(ParticipationState v) => v.booklet;
  static const Field<ParticipationState, Uint8List> _f$booklet = Field(
    'booklet',
    _$booklet,
    opt: true,
  );
  static BookletIssue? _$bookletIssue(ParticipationState v) => v.bookletIssue;
  static const Field<ParticipationState, BookletIssue> _f$bookletIssue = Field(
    'bookletIssue',
    _$bookletIssue,
    opt: true,
  );
  static bool _$bookletLoading(ParticipationState v) => v.bookletLoading;
  static const Field<ParticipationState, bool> _f$bookletLoading = Field(
    'bookletLoading',
    _$bookletLoading,
    opt: true,
    def: false,
  );
  static bool _$bookletVisible(ParticipationState v) => v.bookletVisible;
  static const Field<ParticipationState, bool> _f$bookletVisible = Field(
    'bookletVisible',
    _$bookletVisible,
    opt: true,
    def: false,
  );
  static bool _$busy(ParticipationState v) => v.busy;
  static const Field<ParticipationState, bool> _f$busy = Field(
    'busy',
    _$busy,
    mode: FieldMode.member,
  );
  static bool _$canWrite(ParticipationState v) => v.canWrite;
  static const Field<ParticipationState, bool> _f$canWrite = Field(
    'canWrite',
    _$canWrite,
    mode: FieldMode.member,
  );

  @override
  final MappableFields<ParticipationState> fields = const {
    #status: _f$status,
    #record: _f$record,
    #question: _f$question,
    #answers: _f$answers,
    #localDeadline: _f$localDeadline,
    #remaining: _f$remaining,
    #pendingQuestion: _f$pendingQuestion,
    #pendingOption: _f$pendingOption,
    #saving: _f$saving,
    #submitting: _f$submitting,
    #refreshPending: _f$refreshPending,
    #issue: _f$issue,
    #event: _f$event,
    #booklet: _f$booklet,
    #bookletIssue: _f$bookletIssue,
    #bookletLoading: _f$bookletLoading,
    #bookletVisible: _f$bookletVisible,
    #busy: _f$busy,
    #canWrite: _f$canWrite,
  };

  static ParticipationState _instantiate(DecodingData data) {
    return ParticipationState(
      status: data.dec(_f$status),
      record: data.dec(_f$record),
      question: data.dec(_f$question),
      answers: data.dec(_f$answers),
      localDeadline: data.dec(_f$localDeadline),
      remaining: data.dec(_f$remaining),
      pendingQuestion: data.dec(_f$pendingQuestion),
      pendingOption: data.dec(_f$pendingOption),
      saving: data.dec(_f$saving),
      submitting: data.dec(_f$submitting),
      refreshPending: data.dec(_f$refreshPending),
      issue: data.dec(_f$issue),
      event: data.dec(_f$event),
      booklet: data.dec(_f$booklet),
      bookletIssue: data.dec(_f$bookletIssue),
      bookletLoading: data.dec(_f$bookletLoading),
      bookletVisible: data.dec(_f$bookletVisible),
    );
  }

  @override
  final Function instantiate = _instantiate;
}

mixin ParticipationStateMappable {
  ParticipationStateCopyWith<
    ParticipationState,
    ParticipationState,
    ParticipationState
  >
  get copyWith =>
      _ParticipationStateCopyWithImpl<ParticipationState, ParticipationState>(
        this as ParticipationState,
        $identity,
        $identity,
      );
  @override
  bool operator ==(Object other) {
    return ParticipationStateMapper.ensureInitialized().equalsValue(
      this as ParticipationState,
      other,
    );
  }

  @override
  int get hashCode {
    return ParticipationStateMapper.ensureInitialized().hashValue(
      this as ParticipationState,
    );
  }
}

extension ParticipationStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ParticipationState, $Out> {
  ParticipationStateCopyWith<$R, ParticipationState, $Out>
  get $asParticipationState => $base.as(
    (v, t, t2) => _ParticipationStateCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class ParticipationStateCopyWith<
  $R,
  $In extends ParticipationState,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  MapCopyWith<$R, int, int, ObjectCopyWith<$R, int, int>> get answers;
  $R call({
    ParticipationStatus? status,
    AttemptRecord? record,
    int? question,
    Map<int, int>? answers,
    DateTime? localDeadline,
    Duration? remaining,
    int? pendingQuestion,
    int? pendingOption,
    bool? saving,
    bool? submitting,
    bool? refreshPending,
    AttemptIssue? issue,
    ParticipationEvent? event,
    Uint8List? booklet,
    BookletIssue? bookletIssue,
    bool? bookletLoading,
    bool? bookletVisible,
  });
  ParticipationStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ParticipationStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ParticipationState, $Out>
    implements ParticipationStateCopyWith<$R, ParticipationState, $Out> {
  _ParticipationStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ParticipationState> $mapper =
      ParticipationStateMapper.ensureInitialized();
  @override
  MapCopyWith<$R, int, int, ObjectCopyWith<$R, int, int>> get answers =>
      MapCopyWith(
        $value.answers,
        (v, t) => ObjectCopyWith(v, $identity, t),
        (v) => call(answers: v),
      );
  @override
  $R call({
    ParticipationStatus? status,
    Object? record = $none,
    int? question,
    Map<int, int>? answers,
    Object? localDeadline = $none,
    Duration? remaining,
    Object? pendingQuestion = $none,
    Object? pendingOption = $none,
    bool? saving,
    bool? submitting,
    bool? refreshPending,
    Object? issue = $none,
    Object? event = $none,
    Object? booklet = $none,
    Object? bookletIssue = $none,
    bool? bookletLoading,
    bool? bookletVisible,
  }) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (record != $none) #record: record,
      if (question != null) #question: question,
      if (answers != null) #answers: answers,
      if (localDeadline != $none) #localDeadline: localDeadline,
      if (remaining != null) #remaining: remaining,
      if (pendingQuestion != $none) #pendingQuestion: pendingQuestion,
      if (pendingOption != $none) #pendingOption: pendingOption,
      if (saving != null) #saving: saving,
      if (submitting != null) #submitting: submitting,
      if (refreshPending != null) #refreshPending: refreshPending,
      if (issue != $none) #issue: issue,
      if (event != $none) #event: event,
      if (booklet != $none) #booklet: booklet,
      if (bookletIssue != $none) #bookletIssue: bookletIssue,
      if (bookletLoading != null) #bookletLoading: bookletLoading,
      if (bookletVisible != null) #bookletVisible: bookletVisible,
    }),
  );
  @override
  ParticipationState $make(CopyWithData data) => ParticipationState(
    status: data.get(#status, or: $value.status),
    record: data.get(#record, or: $value.record),
    question: data.get(#question, or: $value.question),
    answers: data.get(#answers, or: $value.answers),
    localDeadline: data.get(#localDeadline, or: $value.localDeadline),
    remaining: data.get(#remaining, or: $value.remaining),
    pendingQuestion: data.get(#pendingQuestion, or: $value.pendingQuestion),
    pendingOption: data.get(#pendingOption, or: $value.pendingOption),
    saving: data.get(#saving, or: $value.saving),
    submitting: data.get(#submitting, or: $value.submitting),
    refreshPending: data.get(#refreshPending, or: $value.refreshPending),
    issue: data.get(#issue, or: $value.issue),
    event: data.get(#event, or: $value.event),
    booklet: data.get(#booklet, or: $value.booklet),
    bookletIssue: data.get(#bookletIssue, or: $value.bookletIssue),
    bookletLoading: data.get(#bookletLoading, or: $value.bookletLoading),
    bookletVisible: data.get(#bookletVisible, or: $value.bookletVisible),
  );

  @override
  ParticipationStateCopyWith<$R2, ParticipationState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ParticipationStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

