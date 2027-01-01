// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'written_cubit.dart';

class WrittenStateMapper extends ClassMapperBase<WrittenState> {
  WrittenStateMapper._();

  static WrittenStateMapper? _instance;
  static WrittenStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = WrittenStateMapper._());
      LocalDescriptiveAttemptMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'WrittenState';

  static WrittenStatus _$status(WrittenState v) => v.status;
  static const Field<WrittenState, WrittenStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: WrittenStatus.initial,
  );
  static LocalDescriptiveAttempt? _$attempt(WrittenState v) => v.attempt;
  static const Field<WrittenState, LocalDescriptiveAttempt> _f$attempt = Field(
    'attempt',
    _$attempt,
    opt: true,
  );
  static DateTime? _$localDeadline(WrittenState v) => v.localDeadline;
  static const Field<WrittenState, DateTime> _f$localDeadline = Field(
    'localDeadline',
    _$localDeadline,
    opt: true,
  );
  static WrittenIssue? _$issue(WrittenState v) => v.issue;
  static const Field<WrittenState, WrittenIssue> _f$issue = Field(
    'issue',
    _$issue,
    opt: true,
  );
  static Uint8List? _$booklet(WrittenState v) => v.booklet;
  static const Field<WrittenState, Uint8List> _f$booklet = Field(
    'booklet',
    _$booklet,
    opt: true,
  );
  static BookletIssue? _$bookletIssue(WrittenState v) => v.bookletIssue;
  static const Field<WrittenState, BookletIssue> _f$bookletIssue = Field(
    'bookletIssue',
    _$bookletIssue,
    opt: true,
  );
  static String? _$previewId(WrittenState v) => v.previewId;
  static const Field<WrittenState, String> _f$previewId = Field(
    'previewId',
    _$previewId,
    opt: true,
  );
  static Uint8List? _$previewBytes(WrittenState v) => v.previewBytes;
  static const Field<WrittenState, Uint8List> _f$previewBytes = Field(
    'previewBytes',
    _$previewBytes,
    opt: true,
  );
  static bool _$previewFailed(WrittenState v) => v.previewFailed;
  static const Field<WrittenState, bool> _f$previewFailed = Field(
    'previewFailed',
    _$previewFailed,
    opt: true,
    def: false,
  );
  static bool _$open(WrittenState v) => v.open;
  static const Field<WrittenState, bool> _f$open = Field(
    'open',
    _$open,
    opt: true,
    def: false,
  );
  static bool _$loadingBooklet(WrittenState v) => v.loadingBooklet;
  static const Field<WrittenState, bool> _f$loadingBooklet = Field(
    'loadingBooklet',
    _$loadingBooklet,
    opt: true,
    def: false,
  );
  static bool _$writable(WrittenState v) => v.writable;
  static const Field<WrittenState, bool> _f$writable = Field(
    'writable',
    _$writable,
    mode: FieldMode.member,
  );

  @override
  final MappableFields<WrittenState> fields = const {
    #status: _f$status,
    #attempt: _f$attempt,
    #localDeadline: _f$localDeadline,
    #issue: _f$issue,
    #booklet: _f$booklet,
    #bookletIssue: _f$bookletIssue,
    #previewId: _f$previewId,
    #previewBytes: _f$previewBytes,
    #previewFailed: _f$previewFailed,
    #open: _f$open,
    #loadingBooklet: _f$loadingBooklet,
    #writable: _f$writable,
  };

  static WrittenState _instantiate(DecodingData data) {
    return WrittenState(
      status: data.dec(_f$status),
      attempt: data.dec(_f$attempt),
      localDeadline: data.dec(_f$localDeadline),
      issue: data.dec(_f$issue),
      booklet: data.dec(_f$booklet),
      bookletIssue: data.dec(_f$bookletIssue),
      previewId: data.dec(_f$previewId),
      previewBytes: data.dec(_f$previewBytes),
      previewFailed: data.dec(_f$previewFailed),
      open: data.dec(_f$open),
      loadingBooklet: data.dec(_f$loadingBooklet),
    );
  }

  @override
  final Function instantiate = _instantiate;
}

mixin WrittenStateMappable {
  WrittenStateCopyWith<WrittenState, WrittenState, WrittenState> get copyWith =>
      _WrittenStateCopyWithImpl<WrittenState, WrittenState>(
        this as WrittenState,
        $identity,
        $identity,
      );
  @override
  bool operator ==(Object other) {
    return WrittenStateMapper.ensureInitialized().equalsValue(
      this as WrittenState,
      other,
    );
  }

  @override
  int get hashCode {
    return WrittenStateMapper.ensureInitialized().hashValue(
      this as WrittenState,
    );
  }
}

extension WrittenStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, WrittenState, $Out> {
  WrittenStateCopyWith<$R, WrittenState, $Out> get $asWrittenState =>
      $base.as((v, t, t2) => _WrittenStateCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class WrittenStateCopyWith<$R, $In extends WrittenState, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  LocalDescriptiveAttemptCopyWith<
    $R,
    LocalDescriptiveAttempt,
    LocalDescriptiveAttempt
  >?
  get attempt;
  $R call({
    WrittenStatus? status,
    LocalDescriptiveAttempt? attempt,
    DateTime? localDeadline,
    WrittenIssue? issue,
    Uint8List? booklet,
    BookletIssue? bookletIssue,
    String? previewId,
    Uint8List? previewBytes,
    bool? previewFailed,
    bool? open,
    bool? loadingBooklet,
  });
  WrittenStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _WrittenStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, WrittenState, $Out>
    implements WrittenStateCopyWith<$R, WrittenState, $Out> {
  _WrittenStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<WrittenState> $mapper =
      WrittenStateMapper.ensureInitialized();
  @override
  LocalDescriptiveAttemptCopyWith<
    $R,
    LocalDescriptiveAttempt,
    LocalDescriptiveAttempt
  >?
  get attempt => $value.attempt?.copyWith.$chain((v) => call(attempt: v));
  @override
  $R call({
    WrittenStatus? status,
    Object? attempt = $none,
    Object? localDeadline = $none,
    Object? issue = $none,
    Object? booklet = $none,
    Object? bookletIssue = $none,
    Object? previewId = $none,
    Object? previewBytes = $none,
    bool? previewFailed,
    bool? open,
    bool? loadingBooklet,
  }) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (attempt != $none) #attempt: attempt,
      if (localDeadline != $none) #localDeadline: localDeadline,
      if (issue != $none) #issue: issue,
      if (booklet != $none) #booklet: booklet,
      if (bookletIssue != $none) #bookletIssue: bookletIssue,
      if (previewId != $none) #previewId: previewId,
      if (previewBytes != $none) #previewBytes: previewBytes,
      if (previewFailed != null) #previewFailed: previewFailed,
      if (open != null) #open: open,
      if (loadingBooklet != null) #loadingBooklet: loadingBooklet,
    }),
  );
  @override
  WrittenState $make(CopyWithData data) => WrittenState(
    status: data.get(#status, or: $value.status),
    attempt: data.get(#attempt, or: $value.attempt),
    localDeadline: data.get(#localDeadline, or: $value.localDeadline),
    issue: data.get(#issue, or: $value.issue),
    booklet: data.get(#booklet, or: $value.booklet),
    bookletIssue: data.get(#bookletIssue, or: $value.bookletIssue),
    previewId: data.get(#previewId, or: $value.previewId),
    previewBytes: data.get(#previewBytes, or: $value.previewBytes),
    previewFailed: data.get(#previewFailed, or: $value.previewFailed),
    open: data.get(#open, or: $value.open),
    loadingBooklet: data.get(#loadingBooklet, or: $value.loadingBooklet),
  );

  @override
  WrittenStateCopyWith<$R2, WrittenState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _WrittenStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

